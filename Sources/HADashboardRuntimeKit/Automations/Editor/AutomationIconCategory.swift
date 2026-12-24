import Foundation

/// The kinds of icons `frontend/get_icons` has for what automations are made of.
public enum AutomationIconCategory: String, CaseIterable, Sendable {
    case services
    case triggers
    case conditions

    /// The key an answer has each one's icon under (`resources.light.turn_on.service`).
    var iconKey: String {
        switch self {
        case .services: "service"
        case .triggers: "trigger"
        case .conditions: "condition"
        }
    }
}
