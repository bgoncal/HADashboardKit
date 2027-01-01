import Foundation

/// The apps that have an integration's panel to be configured in, by their slug
/// (`APP_PANEL_DOMAINS`).
public enum SerialAppIntegration: String, CaseIterable, Sendable {
    case openThreadBorderRouter = "core_openthread_border_router"

    /// The integration whose panel it is.
    public var domain: String {
        switch self {
        case .openThreadBorderRouter: "thread"
        }
    }
}
