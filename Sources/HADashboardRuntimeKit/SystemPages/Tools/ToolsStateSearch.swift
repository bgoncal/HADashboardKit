import Foundation

/// The states tool's search, as the frontend's `searchIds` reads it: every word of the search has
/// to be found in what is known of the entity, whatever its case and accents; words can be found
/// in different parts, and a `*` matches anything within one part.
public struct ToolsStateSearch: Sendable {
    private let terms: [Term]

    private enum Term: Sendable {
        case plain(String)
        case wildcard(ToolsWildcard)
    }

    public init(_ search: String) {
        self.terms = Self.normalize(search)
            .split(whereSeparator: \.isWhitespace)
            .map { term in term.contains("*") ? .wildcard(ToolsWildcard(String(term))) : .plain(String(term)) }
    }

    /// Whether the search has no word, which every entity matches.
    public var isEmpty: Bool {
        terms.isEmpty
    }

    /// Whether every word is found in the parts known of an entity (its id, names, state,
    /// attributes…), each part a line of its own so nothing matches across two.
    public func matches(parts: [String]) -> Bool {
        guard !terms.isEmpty else {
            return true
        }
        let text = Self.normalize(parts.filter { !$0.isEmpty }.joined(separator: "\n"))
        return terms.allSatisfy { term in
            switch term {
            case let .plain(word): text.contains(word)
            case let .wildcard(wildcard): wildcard.matches(text)
            }
        }
    }

    /// Lowercased and without diacritics, as the frontend's `stripDiacritics(text.toLowerCase())`.
    static func normalize(_ text: String) -> String {
        text.lowercased().folding(options: .diacriticInsensitive, locale: Locale(identifier: "en_US_POSIX"))
    }
}
