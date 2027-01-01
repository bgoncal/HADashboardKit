import Foundation

/// Why the Marketplace takes no new repositories (`DISABLED_REASONS`).
public enum MarketplaceDisabledReason: String, CaseIterable, Sendable {
    case invalidToken = "invalid_token"
    case rateLimit = "rate_limit"
    case removed
    case unknown

    public init(_ text: String) {
        self = MarketplaceDisabledReason(rawValue: text) ?? .unknown
    }
}
