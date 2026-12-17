import Foundation

/// A badge in a view's header: the frontend's `LovelaceBadgeConfig`.
public struct HADashboardBadge: Equatable, Sendable, Identifiable {
    public let id: String
    public let type: String
    public let content: HADashboardBadgeContent
    public let visibility: [HADashboardCondition]
    /// A strategy can hand back a badge it wants left out.
    public let isDisabled: Bool
    /// The whole configuration, for what the typed model does not carry.
    public let raw: HADashboardValue

    init(value: HADashboardValue, index: Int) {
        // A bare entity id is the oldest way to write a badge.
        let value: HADashboardValue = value.stringValue.map { ["type": "entity", "entity": .string($0)] } ?? value
        self.raw = value
        self.type = value["type"]?.stringValue ?? "entity"
        self.visibility = HADashboardCondition.list(from: value["visibility"])
        self.isDisabled = value["disabled"]?.boolValue ?? false
        switch type {
        case "entity":
            if let badge = HADashboardEntityBadge(value: value) {
                self.content = .entity(badge)
            } else {
                self.content = .unknown
            }
        case "shortcut":
            self.content = .shortcut(HADashboardShortcutBadge(value: value))
        case "alert":
            self.content = HADashboardAlertBadge(value: value).map(HADashboardBadgeContent.alert) ?? .unknown
        case "state-label":
            self.content = HADashboardStateLabelBadge(value: value).map(HADashboardBadgeContent.stateLabel) ?? .unknown
        case "entity-filter":
            self.content = .entityFilter(HADashboardEntityFilterBadge(value: value))
        case "power-total", "water-total", "gas-total":
            self.content = HADashboardEnergyTotalBadge(type: type, value: value)
                .map(HADashboardBadgeContent.energyTotal) ?? .unknown
        case "error":
            self.content = .error(value["error"]?.stringValue)
        default:
            self.content = .unknown
        }
        self.id = "\(index):\(type):\(value["entity"]?.stringValue ?? "")"
    }

    static func list(from value: HADashboardValue?) -> [HADashboardBadge] {
        (value?.arrayValue ?? []).enumerated().map { index, badge in
            HADashboardBadge(value: badge, index: index)
        }
    }
}
