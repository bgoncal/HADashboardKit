import Foundation

public extension AutomationTriggerType {
    /// The icon of the type (`TRIGGER_ICONS`).
    /// `nil` for one that has none of its own.
    var icon: MaterialDesignIcons? {
        switch self {
        case .calendar: .calendarIcon
        case .device: .devicesIcon
        case .event: .gestureDoubleTapIcon
        case .state: .stateMachineIcon
        case .geoLocation: .mapMarkerIcon
        case .homeassistant: .homeAssistantIcon
        case .mqtt: .swapHorizontalIcon
        case .numericState: .numericIcon
        case .sun: .weatherSunnyIcon
        case .conversation: .microphoneMessageIcon
        case .tag: .nfcVariantIcon
        case .template: .codeBracesIcon
        case .time: .clockOutlineIcon
        case .timePattern: .avTimerIcon
        case .webhook: .webhookIcon
        case .persistentNotification: .messageAlertIcon
        case .zone: .mapMarkerRadiusIcon
        case .list: .formatListBulletedIcon
        case .platform, .unknown: nil
        }
    }
}
