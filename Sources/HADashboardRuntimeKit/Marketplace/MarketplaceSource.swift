import Foundation

/// Where a repository comes from: the community catalog, or a link someone added (`SOURCE_ORDER`).
public enum MarketplaceSource: String, CaseIterable, Sendable {
    case catalog
    case custom

    /// The order the list groups them in.
    public var order: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }
}
