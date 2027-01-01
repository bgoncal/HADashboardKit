import Foundation

/// The codes the Marketplace's commands fail with that mean something to its pages
/// (`src/data/marketplace/websocket.ts`).
public enum MarketplaceErrorCode: String, CaseIterable, Sendable {
    /// Adding a custom repository needs a GitHub connection.
    case gitHubNotConnected = "github_not_connected"
    /// The integration is not loaded yet, or not any more.
    case notLoaded = "not_loaded"
    /// GitHub answers no more requests for now; connecting an account raises the limit.
    case gitHubRateLimited = "github_rate_limited"
    /// Nothing is installed or added until the warning is accepted.
    case warningNotAccepted = "warning_not_accepted"
    /// Any other code.
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(MarketplaceErrorCode.init(rawValue:)) ?? .unknown
    }
}
