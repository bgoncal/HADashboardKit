import Foundation

public extension AutomationActionType {
    /// The icon of the type (`ACTION_ICONS`); an action has the server's before this one.
    /// `nil` for one that has none of its own.
    var icon: MaterialDesignIcons? {
        switch self {
        case .checkCondition: .abTestingIcon
        case .delay: .timerOutlineIcon
        case .fireEvent: .gestureDoubleTapIcon
        case .service: .roomServiceIcon
        case .waitTemplate: .codeBracesIcon
        case .waitForTrigger: .trafficLightIcon
        case .repeat: .refreshIcon
        case .choose: .arrowDecisionIcon
        case .if: .callSplitIcon
        case .deviceAction: .devicesIcon
        case .stop: .handBackRightIcon
        case .sequence: .formatListNumberedIcon
        case .parallel: .shuffleDisabledIcon
        case .variables: .applicationVariableOutlineIcon
        case .setConversationResponse: .bullhornIcon
        case .unknown: nil
        }
    }
}
