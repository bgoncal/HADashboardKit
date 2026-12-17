import Foundation

/// The `error` card: what the frontend shows in place of a card it could not create.
/// `ErrorCardConfig` in the frontend.
public struct HADashboardErrorCard: Equatable, Sendable {
    public let error: String?
    public let message: String?
    /// The configuration of the card that could not be created.
    public let originalConfiguration: HADashboardValue?
    public let severity: HADashboardErrorCardSeverity?

    public init(value: HADashboardValue) {
        self.error = value["error"]?.stringValue
        self.message = value["message"]?.stringValue
        self.originalConfiguration = value["origConfig"]
        self.severity = value.word("severity", unknown: .unknown)
    }
}
