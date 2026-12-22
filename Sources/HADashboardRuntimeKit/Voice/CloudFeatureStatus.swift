import Foundation

/// How a feature of Home Assistant Cloud stands, as the account page writes it beside a coloured
/// dot (`cloud-account-overview._onOffStatus`, `_remoteStatus`).
public enum CloudFeatureStatus: String, CaseIterable, Sendable {
    case on
    case off
    /// Switched on, but there is no active subscription to run it with.
    case inactive
    /// Remote access whose certificate is not ready yet.
    case preparing
    case error

    /// A feature that is switched on or off (`_onOffStatus`): on only works with a subscription.
    public init(isEnabled: Bool, hasActiveSubscription: Bool) {
        if isEnabled, !hasActiveSubscription {
            self = .inactive
        } else {
            self = isEnabled ? .on : .off
        }
    }

    /// Remote access (`_remoteStatus`): on once its certificate is ready.
    public init(remoteOf status: CloudStatus) {
        guard status.preferences.isRemoteEnabled else {
            self = .off
            return
        }
        guard status.hasActiveSubscription else {
            self = .inactive
            return
        }
        switch status.remoteCertificateStatus {
        case .ready: self = .on
        case .error: self = .error
        default: self = .preparing
        }
    }

    /// The dot beside it.
    public var dot: CloudStatusDot {
        switch self {
        case .on: .enabled
        case .preparing: .warning
        case .off, .inactive, .error: .disabled
        }
    }
}
