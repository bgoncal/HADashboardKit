import Foundation

/// The `entity` card: one entity's state, or one of its attributes, in large type.
/// `EntityCardConfig` in the frontend.
public struct HADashboardEntityCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let color: String?
    /// The attribute shown in place of the state.
    public let attribute: String?
    public let unit: String?
    public let tapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.attribute = value["attribute"]?.stringValue
        self.unit = value["unit"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
    }
}
