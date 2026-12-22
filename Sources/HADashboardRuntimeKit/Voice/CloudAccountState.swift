import Foundation

/// What the account page says of the subscription (`cloud-account-overview._accountState`): what
/// its provider says of it, weighed against whether the server holds it for active.
public enum CloudAccountState: String, CaseIterable, Sendable {
    case subscribed
    case trial
    case canceled
    case expired
    case unknown

    /// - Parameters:
    ///   - status: what `cloud/subscription` says, `nil` while it is not read or says nothing.
    ///   - isActive: `active_subscription` of `cloud/status`.
    public init(status: CloudSubscriptionStatus?, isActive: Bool) {
        switch status {
        case .trialing:
            self = isActive ? .trial : .expired
        case .active:
            self = isActive ? .subscribed : .expired
        case .canceled:
            self = .canceled
        case .expired:
            self = .expired
        case .unknown:
            self = isActive ? .unknown : .expired
        case nil:
            self = isActive ? .subscribed : .expired
        }
    }
}
