import Foundation

/// The `gauge` card: a number on a dial. `GaugeCardConfig` in the frontend.
public struct HADashboardGaugeCard: Equatable, Sendable {
    public let entity: String
    /// The attribute shown in place of the state.
    public let attribute: String?
    public let name: HADashboardEntityContent?
    public let unit: String?
    public let min: Double
    public let max: Double
    /// Whether the dial is bands of colour under a needle, rather than an arc filled up to the
    /// value in the colour of the band the value is in.
    public let hasNeedle: Bool
    /// The colours of the dial, by where each starts. `severity` is read into the same form, with
    /// the frontend's names for its three colours.
    public let segments: [HADashboardGaugeSegment]
    /// The dial's colour when no band says otherwise: a colour of the theme or a CSS one.
    public let color: String?
    public let tapAction: HADashboardAction?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.attribute = value["attribute"]?.stringValue
        self.name = HADashboardEntityContent(name: value["name"])
        self.unit = value["unit"]?.stringValue
        self.min = value["min"]?.doubleValue ?? 0
        self.max = value["max"]?.doubleValue ?? 100
        self.hasNeedle = value["needle"]?.boolValue ?? false
        self.segments = HADashboardGaugeSegment.list(segments: value["segments"], severity: value["severity"])
        self.color = value["color"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.theme = value["theme"]?.stringValue
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
