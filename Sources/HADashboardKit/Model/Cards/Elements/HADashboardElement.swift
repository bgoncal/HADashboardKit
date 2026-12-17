import Foundation

/// Something placed over the picture of a `picture-elements` card: the frontend's
/// `LovelaceElementConfig`.
///
/// What it is says which of its options mean something: an element only has the options the
/// frontend gives its kind, and the others are `nil`.
public struct HADashboardElement: Equatable, Sendable, Identifiable {
    public let id: String
    /// The element's `type`, as written.
    public let type: String
    public let kind: HADashboardElementKind
    /// Where the element is and how it looks, as CSS: `top`, `left`, `transform`, `color`…
    public let style: [String: String]
    public let entity: String?
    /// What a state badge is called.
    public let name: String?
    /// The element's tooltip, or what a service button says.
    public let title: String?
    public let icon: String?
    public let image: HADashboardImage?
    /// An `image` or `person` entity whose picture is shown.
    public let imageEntity: String?
    /// A picture for each state the entity can be in, by state.
    public let stateImage: HADashboardValue?
    /// The camera whose picture is shown.
    public let cameraImage: String?
    public let cameraView: HADashboardCameraView?
    /// The picture shown instead while the interface is dark.
    public let darkModeImage: String?
    /// A CSS filter put on the picture while the interface is dark.
    public let darkModeFilter: String?
    /// A CSS filter put on the picture.
    public let filter: String?
    /// A CSS filter for each state the entity can be in, by state.
    public let stateFilter: HADashboardValue?
    /// The picture's shape: `16:9`, `50%` or `1.78`.
    public let aspectRatio: String?
    /// The attribute a state label writes in place of the state.
    public let attribute: String?
    public let prefix: String?
    public let suffix: String?
    /// Whether a state icon takes the colour of its entity's state.
    public let usesStateColor: Bool?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    /// What a service button performs.
    public let call: HADashboardServiceCall?
    /// When a conditional element shows its elements.
    public let conditions: [HADashboardCondition]
    /// The elements a conditional element shows.
    public let elements: [HADashboardElement]
    /// The whole configuration, for what the typed model does not carry.
    public let raw: HADashboardValue

    init(value: HADashboardValue, index: Int) {
        let type = value["type"]?.stringValue ?? ""
        self.type = type
        self.kind = HADashboardElementKind(type: type)
        self.id = "\(index):\(type):\(value["entity"]?.stringValue ?? "")"
        self.style = value["style"]?.objectValue?.compactMapValues(\.stringValue) ?? [:]
        self.entity = value["entity"]?.stringValue
        self.name = value["name"]?.stringValue
        self.title = value["title"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.image = HADashboardImage(value: value["image"])
        self.imageEntity = value["image_entity"]?.stringValue
        self.stateImage = value["state_image"]
        self.cameraImage = value["camera_image"]?.stringValue
        self.cameraView = value.word("camera_view", unknown: .unknown)
        self.darkModeImage = value["dark_mode_image"]?.stringValue
        self.darkModeFilter = value["dark_mode_filter"]?.stringValue
        self.filter = value["filter"]?.stringValue
        self.stateFilter = value["state_filter"]
        self.aspectRatio = value["aspect_ratio"]?.stringValue
        self.attribute = value["attribute"]?.stringValue
        self.prefix = value["prefix"]?.stringValue
        self.suffix = value["suffix"]?.stringValue
        self.usesStateColor = value["state_color"]?.boolValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        // `service` and `service_data` are the names from before actions were called actions.
        let action = value["action"]?.stringValue ?? value["service"]?.stringValue
        if let parts = action?.split(separator: ".", maxSplits: 1), parts.count == 2 {
            self.call = HADashboardServiceCall(
                domain: String(parts[0]),
                service: String(parts[1]),
                target: value["target"],
                data: value["data"] ?? value["service_data"]
            )
        } else {
            self.call = nil
        }
        self.conditions = HADashboardCondition.list(from: value["conditions"])
        self.elements = HADashboardElement.list(from: value["elements"])
        self.raw = value
    }

    static func list(from value: HADashboardValue?) -> [HADashboardElement] {
        (value?.arrayValue ?? []).enumerated().map { index, element in
            HADashboardElement(value: element, index: index)
        }
    }

    /// The types this element holds that have no model, itself included.
    var unknownTypes: [String] {
        var types = elements.flatMap(\.unknownTypes)
        if case let .unknown(type) = kind {
            types.insert(type, at: 0)
        }
        return types
    }
}
