import Foundation

/// What `cloud/subscribe_events` says happened (`CloudEvent.type`).
public enum CloudEventType: String, CaseIterable, Sendable {
    case login
    case logout
    case autoLoginCancelled = "auto_login_cancelled"
    case autoLoginFailed = "auto_login_failed"
    case unknown

    /// The type of a message of the subscription.
    public init(event: HADashboardValue) {
        self = event["type"]?.stringValue.flatMap(CloudEventType.init(rawValue:)) ?? .unknown
    }
}
