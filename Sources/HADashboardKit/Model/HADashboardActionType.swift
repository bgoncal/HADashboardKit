import Foundation

/// What a tap can be set to do, by the word an `action` is written with: the frontend's
/// `ActionConfig["action"]`.
public enum HADashboardActionType: String, CaseIterable, Sendable {
    case moreInfo = "more-info"
    case toggle
    case navigate
    case url
    case performAction = "perform-action"
    case assist
    case none
    case fireDomEvent = "fire-dom-event"
    /// The word older dashboards use for ``performAction``.
    case callService = "call-service"
    case unknown

    /// The actions a card's editor offers when it does not say which: the frontend's
    /// `DEFAULT_ACTIONS`.
    public static let offered: [HADashboardActionType] = [
        .moreInfo, .toggle, .navigate, .url, .performAction, .assist, .none,
    ]
}
