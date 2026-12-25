import Foundation

/// What an automation's, a scene's or a script's state says of it right now: the state itself
/// (an automation's `on`, a scene's moment it was last activated) and when it last ran.
public struct AutomationsLiveState: Equatable, Sendable {
    public let state: String
    /// The `last_triggered` attribute of an automation or a script, as the server writes it.
    public let lastTriggered: String?

    public init(state: String, lastTriggered: String? = nil) {
        self.state = state
        self.lastTriggered = lastTriggered
    }

    /// When it last ran: a scene's state is the moment it was last activated, an automation and a
    /// script say it in `last_triggered`. `nil` for one that never did.
    public func lastRun(of kind: ConfigAutomationKind) -> Date? {
        switch kind {
        case .scene: ServerDate.date(.string(state))
        case .automation, .script: ServerDate.date(lastTriggered.map(HADashboardValue.string))
        }
    }

    /// Whether an automation is on; a scene and a script always are.
    public func isEnabled(of kind: ConfigAutomationKind) -> Bool {
        kind != .automation || state == "on"
    }

    public var isUnavailable: Bool {
        state == "unavailable"
    }
}
