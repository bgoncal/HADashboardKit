import Foundation

/// What the list can be grouped by, by the name an address gives it.
public enum MarketplaceGrouping: String, CaseIterable, Sendable {
    case status
    case type
    case source
}
