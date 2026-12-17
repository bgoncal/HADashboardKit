import Foundation

/// The `toggle-group` card: one switch for several entities, on while any of them is.
/// `ToggleGroupCardConfig` in the frontend.
public struct HADashboardToggleGroupCard: Equatable, Sendable {
    public let entities: [String]
    public let color: String?
    public let title: String?
    public let isVertical: Bool?

    public init(value: HADashboardValue) {
        self.entities = value["entities"]?.stringArrayValue ?? []
        self.color = value["color"]?.stringValue
        self.title = value["title"]?.stringValue
        self.isVertical = value["vertical"]?.boolValue
    }
}
