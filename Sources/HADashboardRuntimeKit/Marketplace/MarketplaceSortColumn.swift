import Foundation

/// What the list can be sorted by, by the name an address gives it (`urlName` of the columns of
/// `ha-marketplace-dashboard.ts`).
public enum MarketplaceSortColumn: String, CaseIterable, Sendable {
    case name
    case downloads
    case stars
    case lastUpdated = "last_updated"
    case installedVersion = "installed_version"
    case availableVersion = "available_version"
    case status
    case type
    case source
}
