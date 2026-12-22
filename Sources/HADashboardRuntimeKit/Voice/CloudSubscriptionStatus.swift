import Foundation

/// How a Home Assistant Cloud subscription stands with its provider (`SubscriptionStatus`).
public enum CloudSubscriptionStatus: String, CaseIterable, Sendable {
    case active
    case canceled
    case expired
    case trialing
    case unknown
}
