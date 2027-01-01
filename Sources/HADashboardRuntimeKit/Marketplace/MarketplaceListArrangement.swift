import Foundation

/// How a tab lists its repositories: narrowed down, searched, sorted and grouped.
public struct MarketplaceListArrangement: Equatable, Sendable {
    public var search: String
    public var filters: MarketplaceFilters
    /// `nil` lists installed ones first, then new ones, then the most starred.
    public var sort: MarketplaceSort?
    /// `nil` lists everything together.
    public var grouping: MarketplaceGrouping?

    public init(
        search: String = "",
        filters: MarketplaceFilters = MarketplaceFilters(),
        sort: MarketplaceSort? = nil,
        grouping: MarketplaceGrouping? = .status
    ) {
        self.search = search
        self.filters = filters
        self.sort = sort
        self.grouping = grouping
    }

    /// Takes over what a link says to show.
    public mutating func apply(_ link: MarketplaceBrowseLink) {
        search = link.search
        filters = link.filters
        sort = link.sort ?? sort
        grouping = link.grouping ?? grouping
    }

    /// Sorts by a column: ascending first, descending when it is picked again, then not any more, as
    /// the headings of the frontend's table do.
    public mutating func choose(_ column: MarketplaceSortColumn) {
        guard sort?.column == column else {
            sort = MarketplaceSort(column)
            return
        }
        sort = sort?.isDescending == true ? nil : MarketplaceSort(column, isDescending: true)
    }

    /// What the list shows of the repositories a tab has.
    public func sections(
        of repositories: [MarketplaceRepository],
        words: MarketplaceListWords
    ) -> [MarketplaceListSection] {
        let listed = sorted(
            MarketplaceSearch(search).results(in: repositories.filter(filters.matches)),
            words: words
        )
        guard !listed.isEmpty else {
            return []
        }
        switch grouping {
        case nil:
            return [MarketplaceListSection(kind: .all, repositories: listed)]
        case .status:
            return Self.sections(listed, in: MarketplaceRepositoryStatus.allCases, by: \.status) { .status($0) }
        case .type:
            let types = MarketplaceRepositoryType.allCases.sorted {
                Self.compare(words.type($0), words.type($1)) == .orderedAscending
            }
            return Self.sections(listed, in: types, by: \.type) { .type($0) }
        case .source:
            return Self.sections(listed, in: MarketplaceSource.allCases, by: \.source) { .source($0) }
        }
    }

    private static func sections<Value: Hashable>(
        _ repositories: [MarketplaceRepository],
        in order: [Value],
        by value: KeyPath<MarketplaceRepository, Value>,
        kind: (Value) -> MarketplaceListSection.Kind
    ) -> [MarketplaceListSection] {
        let groups = Dictionary(grouping: repositories) { $0[keyPath: value] }
        return order.compactMap { key in
            groups[key].map { MarketplaceListSection(kind: kind(key), repositories: $0) }
        }
    }

    private func sorted(
        _ repositories: [MarketplaceRepository],
        words: MarketplaceListWords
    ) -> [MarketplaceRepository] {
        let byDefault = repositories.sorted(by: Self.isBefore)
        guard let sort else {
            return byDefault
        }
        // What compares the same keeps the order it has without a sort.
        return byDefault.enumerated().sorted { left, right in
            switch Self.compare(left.element, right.element, by: sort.column, words: words) {
            case .orderedSame: left.offset < right.offset
            case .orderedAscending: !sort.isDescending
            case .orderedDescending: sort.isDescending
            }
        }.map(\.element)
    }

    /// Installed first, then new ones, then the most starred (`compareRepositories`).
    private static func isBefore(_ left: MarketplaceRepository, _ right: MarketplaceRepository) -> Bool {
        if left.isInstalled != right.isInstalled {
            return left.isInstalled
        }
        if left.isNew != right.isNew {
            return left.isNew
        }
        if left.stars != right.stars {
            return left.stars > right.stars
        }
        return compare(left.name, right.name) == .orderedAscending
    }

    private static func compare(
        _ left: MarketplaceRepository,
        _ right: MarketplaceRepository,
        by column: MarketplaceSortColumn,
        words: MarketplaceListWords
    ) -> ComparisonResult {
        switch column {
        case .name: compare(left.name, right.name)
        case .downloads: compare(left.downloads, right.downloads)
        case .stars: compare(left.stars, right.stars)
        case .lastUpdated: compare(left.lastUpdated ?? .distantPast, right.lastUpdated ?? .distantPast)
        case .installedVersion: compare(left.installedVersion, right.installedVersion)
        case .availableVersion: compare(left.availableVersion, right.availableVersion)
        case .status: compare(left.status.order, right.status.order)
        case .type: compare(words.type(left.type), words.type(right.type))
        case .source: compare(left.source.order, right.source.order)
        }
    }

    static func compare(_ left: String, _ right: String) -> ComparisonResult {
        left.compare(right, options: [.caseInsensitive, .diacriticInsensitive])
    }

    private static func compare<Value: Comparable>(_ left: Value, _ right: Value) -> ComparisonResult {
        left == right ? .orderedSame : left < right ? .orderedAscending : .orderedDescending
    }
}
