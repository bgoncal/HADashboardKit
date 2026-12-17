import Foundation

/// A badge at the trailing edge of a heading card: the frontend's `LovelaceHeadingBadgeConfig`.
public struct HADashboardHeadingBadge: Equatable, Sendable, Identifiable {
    public let id: String
    /// The badge's `type`, as written. A badge with none is an `entity` one.
    public let type: String
    public let content: HADashboardHeadingBadgeContent
    public let visibility: [HADashboardCondition]
    /// The whole configuration, for what the typed model does not carry.
    public let raw: HADashboardValue

    /// Reads one badge's configuration.
    public init(value: HADashboardValue) {
        self.init(value: value, index: 0)
    }

    init(value: HADashboardValue, index: Int) {
        // A bare entity id, from when a heading listed entities.
        let value: HADashboardValue = value.stringValue.map { ["type": "entity", "entity": .string($0)] } ?? value
        self.raw = value
        self.type = value["type"]?.stringValue ?? "entity"
        self.visibility = HADashboardCondition.list(from: value["visibility"])
        switch type {
        case "button":
            self.content = .button(HADashboardHeadingButtonBadge(value: value))
        case "entity":
            if let badge = HADashboardHeadingEntityBadge(value: value) {
                self.content = .entity(badge)
            } else {
                self.content = .unknown
            }
        case "error":
            self.content = .error(value["error"]?.stringValue)
        default:
            self.content = .unknown
        }
        self.id = "\(index):\(type):\(value["entity"]?.stringValue ?? value["text"]?.stringValue ?? "")"
    }
}
