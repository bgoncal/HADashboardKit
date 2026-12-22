import Foundation

/// An account that was just made and signs in on its own once its e-mail address is confirmed
/// (`CloudAutoLogin`).
public struct CloudAutoLogin: Equatable, Sendable {
    public var email: String
    /// Why signing in failed, as a key of the frontend's words; `nil` while it waits.
    public var failed: String?

    public init(email: String, failed: String? = nil) {
        self.email = email
        self.failed = failed
    }

    public init?(value: HADashboardValue) {
        guard let email = value["email"]?.stringValue else {
            return nil
        }
        self.init(email: email, failed: value["failed"]?.stringValue)
    }
}
