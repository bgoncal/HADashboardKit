import Foundation

/// A control a tile or area card shows under (or beside) its row: the frontend's
/// `LovelaceCardFeatureConfig`.
///
/// What it is says which of its options mean something: a feature only has the options the
/// frontend gives its kind, and the others are `nil`.
public struct HADashboardCardFeature: Equatable, Sendable, Identifiable {
    public let id: String
    public let kind: HADashboardCardFeatureKind
    /// How the feature lays its choices out, for the features that can do it more than one way.
    public let style: HADashboardCardFeatureStyle?
    /// The choices the feature is limited to, for the features that offer some: the modes of an
    /// alarm, a thermostat or a humidifier, the presets of a fan, the sources of a player, the
    /// options of a select, the commands of a vacuum or a mower, the effects of a light, the
    /// actions of a counter or a timer. `nil` offers all the entity has.
    public let choices: [String]?
    /// What a `button` feature's button says.
    public let actionName: String?
    /// What a `button` feature sends with its press.
    public let data: HADashboardValue?
    /// What a `light-color` feature's slider sets.
    public let lightColorControl: HADashboardLightColorControl?
    /// Whether a `media-player-playback` feature leaves out the controls the player cannot use now.
    public let hidesDisabledControls: Bool?
    /// Whether a volume feature has a button to mute.
    public let showsMuteButton: Bool?
    /// How much a `media-player-volume-buttons` feature changes the volume by, out of 100.
    public let step: Double?
    /// Whether an `update-actions` feature backs up first.
    public let backup: HADashboardUpdateBackup?
    /// How far a graph or a forecast looks, in hours.
    public let hoursToShow: Double?
    /// How far a forecast looks, in days.
    public let daysToShow: Double?
    /// Whether a `trend-graph` feature draws every reading rather than a few per hour.
    public let showsDetail: Bool?
    public let forecastType: HADashboardForecastResolution?
    public let precipitationType: HADashboardPrecipitationType?
    /// The colour a forecast is drawn in.
    public let color: String?
    /// Whether a forecast writes its values over the graph.
    public let showsLabels: Bool?
    /// The buttons of an `area-controls` feature. `nil` is one for every kind of entity the area has.
    public let areaControls: [HADashboardAreaControl]?
    /// Where a `bar-gauge` feature's bar starts and ends.
    public let min: Double?
    public let max: Double?
    /// The colours of a `bar-gauge` feature's bar, by where each starts.
    public let segments: [HADashboardGaugeSegment]
    /// The whole configuration, for the options of a feature this package does not know.
    public let raw: HADashboardValue

    /// A feature with no options of its own, by its `type`: `light-brightness`, `cover-open-close`…
    public init(type: String) {
        self.init(value: ["type": .string(type)], index: 0)
    }

    init(value: HADashboardValue, index: Int) {
        let type = value["type"]?.stringValue ?? ""
        let kind = HADashboardCardFeatureKind(type: type)
        self.id = "\(index):\(type)"
        self.kind = kind
        self.style = value.word("style", unknown: .unknown)
        self.choices = kind.choicesKey.flatMap { value[$0]?.stringArrayValue }
        self.actionName = value["action_name"]?.stringValue
        self.data = value["data"]
        // `controls` is one word for a light's colour and a list for a player or an area.
        self.lightColorControl = kind == .lightColor ? value.word("controls", unknown: .unknown) : nil
        self.hidesDisabledControls = value["hide_disabled_controls"]?.boolValue
        self.showsMuteButton = value["show_mute_button"]?.boolValue
        self.step = value["step"]?.doubleValue
        self.backup = value.word("backup", unknown: .unknown)
        self.hoursToShow = value["hours_to_show"]?.doubleValue
        self.daysToShow = value["days_to_show"]?.doubleValue
        self.showsDetail = value["detail"]?.boolValue
        self.forecastType = value.word("forecast_type", unknown: .unknown)
        self.precipitationType = value.word("precipitation_type", unknown: .unknown)
        self.color = value["color"]?.stringValue
        self.showsLabels = value["show_labels"]?.boolValue
        self.areaControls = kind == .areaControls
            ? value["controls"]?.arrayValue?.compactMap(HADashboardAreaControl.init(value:))
            : nil
        self.min = value["min"]?.doubleValue
        self.max = value["max"]?.doubleValue
        self.segments = HADashboardGaugeSegment.list(segments: value["segments"], severity: value["severity"])
        self.raw = value
    }

    static func list(from value: HADashboardValue?) -> [HADashboardCardFeature] {
        (value?.arrayValue ?? []).enumerated().map { index, feature in
            HADashboardCardFeature(value: feature, index: index)
        }
    }
}
