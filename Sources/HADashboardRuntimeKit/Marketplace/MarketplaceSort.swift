import Foundation

/// How the list is sorted when someone, or a link, picked a column.
public struct MarketplaceSort: Equatable, Sendable {
    public var column: MarketplaceSortColumn
    public var isDescending: Bool

    public init(_ column: MarketplaceSortColumn, isDescending: Bool = false) {
        self.column = column
        self.isDescending = isDescending
    }
}
