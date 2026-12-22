import Foundation

/// What is said, in passing, of a server's startup: the frontend's two startup toasts. Their
/// words are the renderer's to write.
public enum StartupNotice: Equatable, Sendable {
    /// The server is starting, and some of it may not be there yet.
    case starting
    /// The server has started; `issues` integrations failed to set up.
    case started(issues: Int)

    /// How long it is said for, in seconds: `nil` for as long as it is true, until it is
    /// dismissed.
    public var duration: TimeInterval? {
        switch self {
        case .starting: nil
        case let .started(issues): issues > 0 ? 10 : 5
        }
    }
}
