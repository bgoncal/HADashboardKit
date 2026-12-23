import Foundation
import HADashboardKit

/// The badges "By badge" of the badge picker offers (`lovelace-badges.ts` and `hui-badge-picker.ts`).
@MainActor
public struct DashboardBadgeCatalog {
    /// One kind of badge in the picker.
    public struct Entry: Identifiable, Equatable, Sendable {
        public let type: String
        public let name: String
        public let description: String

        public var id: String {
            type
        }
    }

    public let badges: [Entry]

    public init(words: DashboardFrontendWords) {
        badges = Self.types
            .map { type in
                Entry(
                    type: type,
                    name: words.text("badge.\(type).name"),
                    description: words.text("badge.\(type).description")
                )
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The badges a search finds, by what they are called and what they are said to do.
    public func matching(_ search: String) -> [Entry] {
        let terms = search.split(whereSeparator: \.isWhitespace)
        return badges.filter { entry in
            let text = [entry.type, entry.name, entry.description].joined(separator: " ")
            return terms.allSatisfy { text.localizedStandardContains($0) }
        }
    }

    /// What a badge of a configuration is called: its type, for a custom one and for one the
    /// frontend has no name for.
    public nonisolated static func name(ofType type: String, words: DashboardFrontendWords) -> String {
        words.optional("badge.\(type).name") ?? type.replacingOccurrences(of: "custom:", with: "")
    }

    private static let types = ["entity", "shortcut", "alert"]
}
