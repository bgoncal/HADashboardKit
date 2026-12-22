import Foundation

/// What the restart dialog asks before doing (`RestartAction` of `show-restart-confirmation.ts`):
/// restarting Home Assistant, in safe mode or not, and on a server with a Supervisor rebooting or
/// shutting down the host. The quick reload is not among them: it is not asked about.
public enum RestartAction: String, CaseIterable, Sendable {
    case restart
    case reboot
    case shutdown
    case restartSafeMode = "restart-safe-mode"

    /// What the action sends once confirmed.
    public var request: SystemPagesServerRequest {
        switch self {
        case .restart: .restartHomeAssistant(safeMode: false)
        case .restartSafeMode: .restartHomeAssistant(safeMode: true)
        case .reboot: .rebootHost
        case .shutdown: .shutdownHost
        }
    }

    /// Whether the action is the host's, which only a server with a Supervisor offers.
    public var isHostAction: Bool {
        self == .reboot || self == .shutdown
    }
}
