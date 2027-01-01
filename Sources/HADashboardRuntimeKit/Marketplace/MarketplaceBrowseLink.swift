import Foundation

/// How to browse the way an address says it, like
/// `/marketplace/browse?status=new&search=card&sort=stars&direction=desc`
/// (`dashboard-repositories.ts`, `data-table-query-params.ts`).
public struct MarketplaceBrowseLink: Equatable, Sendable {
    /// A link replaces the search and the filters: ones left behind would hide part of what it shows.
    public var search: String
    public var filters: MarketplaceFilters
    /// `nil` keeps what was picked before.
    public var sort: MarketplaceSort?
    public var grouping: MarketplaceGrouping?

    public init(
        search: String = "",
        filters: MarketplaceFilters = MarketplaceFilters(),
        sort: MarketplaceSort? = nil,
        grouping: MarketplaceGrouping? = nil
    ) {
        self.search = search
        self.filters = filters
        self.sort = sort
        self.grouping = grouping
    }

    /// The names of what an address can say.
    private enum Field: String, CaseIterable {
        case status, type, source
        case integrationCategory = "integration_category"
        case connectivity
        case search, sort, direction, group
    }

    private static let descending = "desc"

    /// `nil` when the query says nothing about browsing, so what was picked before stays. Values
    /// this kit does not know are left out.
    public init?(query: String) {
        let parameters = MyLinkQuery.parse(query)
        guard Field.allCases.contains(where: { parameters[$0.rawValue] != nil }) else {
            return nil
        }
        func list(_ field: Field) -> [String] {
            (parameters[field.rawValue] ?? "").split(separator: ",").map(String.init)
        }
        self.init(
            search: parameters[Field.search.rawValue] ?? "",
            filters: MarketplaceFilters(
                statuses: list(.status).map { MarketplaceRepositoryStatus($0) }.filter { $0 != .unknown },
                types: list(.type).map { MarketplaceRepositoryType($0) }.filter { $0 != .unknown },
                sources: list(.source).compactMap(MarketplaceSource.init(rawValue:)),
                integrationCategories: list(.integrationCategory),
                connectivity: list(.connectivity)
            ),
            sort: parameters[Field.sort.rawValue].flatMap(MarketplaceSortColumn.init(rawValue:)).map {
                MarketplaceSort($0, isDescending: parameters[Field.direction.rawValue] == Self.descending)
            },
            grouping: parameters[Field.group.rawValue].flatMap(MarketplaceGrouping.init(rawValue:))
        )
    }

    /// The query as the frontend writes it (`browseUrl`), empty when it says nothing.
    public var query: String {
        let fields: [(Field, String)] = [
            (.status, filters.statuses.map(\.rawValue).joined(separator: ",")),
            (.type, filters.types.map(\.rawValue).joined(separator: ",")),
            (.source, filters.sources.map(\.rawValue).joined(separator: ",")),
            (.integrationCategory, filters.integrationCategories.joined(separator: ",")),
            (.connectivity, filters.connectivity.joined(separator: ",")),
            (.search, search),
            (.sort, sort?.column.rawValue ?? ""),
            // Ascending is what a sort without a direction does.
            (.direction, sort?.isDescending == true ? Self.descending : ""),
            (.group, grouping?.rawValue ?? ""),
        ]
        return MyLinkQuery.string(fields.filter { !$0.1.isEmpty }.map { (name: $0.0.rawValue, value: $0.1) })
    }
}
