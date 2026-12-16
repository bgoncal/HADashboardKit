import Foundation

/// An entity as a row of an entities card or an entry of a glance card: the frontend's
/// `EntityConfig`.
public struct HADashboardEntityRow: Equatable, Sendable, Identifiable {
    public let id: String
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let tapAction: HADashboardAction?

    init?(value: HADashboardValue, index: Int) {
        // A bare entity id is a row with every default.
        if let entity = value.stringValue {
            self.entity = entity
            self.name = nil
            self.icon = nil
            self.tapAction = nil
        } else {
            guard let entity = value["entity"]?.stringValue else {
                return nil
            }
            self.entity = entity
            self.name = HADashboardEntityContent(name: value["name"])
            self.icon = value["icon"]?.stringValue
            self.tapAction = HADashboardAction(value: value["tap_action"])
        }
        self.id = "\(index):\(entity)"
    }
}
