import Foundation

public extension AutomationConditionType {
    /// The icon of the type (`CONDITION_ICONS`).
    /// `nil` for one that has none of its own.
    var icon: MaterialDesignIcons? {
        switch self {
        case .device: .devicesIcon
        case .and: .ampersandIcon
        case .or: .gateOrIcon
        case .not: .notEqualVariantIcon
        case .state: .stateMachineIcon
        case .numericState: .numericIcon
        case .sun: .weatherSunnyIcon
        case .template: .codeBracesIcon
        case .time: .clockOutlineIcon
        case .trigger: .identifierIcon
        case .zone: .mapMarkerRadiusIcon
        case .platform, .unknown: nil
        }
    }
}
