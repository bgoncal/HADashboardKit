import Foundation

/// Why the Marketplace's pages cannot show anything, which only the user can fix.
public enum MarketplaceEntryProblem: Equatable, Sendable {
    /// The integration's entry is gone.
    case removed
    case disabled
    /// It failed to start, with what it says went wrong.
    case failed(reason: String?)
}
