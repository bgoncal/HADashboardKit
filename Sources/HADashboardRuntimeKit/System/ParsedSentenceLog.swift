import Foundation

/// The sentences the parser was given since it was opened or cleared, the last ones first
/// (`tools-assist`'s results).
public struct ParsedSentenceLog: Equatable, Sendable {
    /// A parsed sentence, numbered from 1, as the same sentence can be parsed again.
    public struct Entry: Identifiable, Equatable, Sendable {
        public let id: Int
        public let parsed: ParsedSentence
    }

    public private(set) var entries: [Entry] = []
    private var count = 0

    public init() {}

    public var isEmpty: Bool {
        entries.isEmpty
    }

    /// Puts sentences parsed together before the older ones, in their own order.
    public mutating func add(_ results: [ParsedSentence]) {
        entries = results.enumerated().map { Entry(id: count + $0.offset + 1, parsed: $0.element) } + entries
        count += results.count
    }

    public mutating func clear() {
        entries = []
    }

    /// The results as the frontend downloads them (`intent_results.json`).
    public var json: String? {
        let results = entries.map(\.parsed).map { parsed -> HADashboardValue in
            // Built as an object, as a literal would leave out the results that are `null`.
            .object([
                "sentence": .string(parsed.sentence),
                "language": .string(parsed.language),
                "result": parsed.result ?? .null,
            ])
        }
        let value: HADashboardValue = ["results": .array(results)]
        return (try? JSONSerialization.data(
            withJSONObject: value.anyValue,
            options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        )).map { String(decoding: $0, as: UTF8.self) }
    }
}
