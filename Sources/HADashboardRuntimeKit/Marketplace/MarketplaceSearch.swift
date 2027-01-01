import Foundation

/// A search of the Marketplace's list: every word is in what a repository is found by, whatever its
/// case and accents (`filterDataExact` of `sort-filter-worker.ts`).
public struct MarketplaceSearch: Equatable, Sendable {
    private let terms: [String]

    public init(_ text: String) {
        terms = Self.folded(text).split(whereSeparator: \.isWhitespace).map(String.init)
    }

    /// The repositories it finds, all of them for an empty search.
    public func results(in repositories: [MarketplaceRepository]) -> [MarketplaceRepository] {
        terms.isEmpty ? repositories : repositories.filter(matches)
    }

    func matches(_ repository: MarketplaceRepository) -> Bool {
        matches([
            repository.name, repository.summary, repository.authors.joined(separator: " "),
            repository.domain ?? "", repository.fullName, repository.id, repository.topics.joined(separator: " "),
        ])
    }

    func matches(_ fields: [String]) -> Bool {
        // A single word is in one of the fields; several can be spread over them.
        let text = fields.map(Self.folded).joined(separator: terms.count == 1 ? "\n" : " ")
        return terms.allSatisfy(text.contains)
    }

    private static func folded(_ text: String) -> String {
        text.lowercased().folding(options: .diacriticInsensitive, locale: nil)
    }
}
