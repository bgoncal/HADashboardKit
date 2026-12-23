import Foundation

/// What the frontend says, by its own translation keys: the dashboard editor names some two
/// thousand settings of cards, features and badges, and reads each by the key the frontend keeps it
/// under rather than by a property of its own.
///
/// A key of `ui.panel.lovelace.editor` leaves that part out (`card.tile.name`); any other is
/// written in full (`ui.components.color-picker.none`). An app that has the user's language gives
/// its lookup to ``init(lookup:)``; what that does not know is said in English.
public final class DashboardFrontendWords: Sendable {
    /// The words in English.
    public static let english = DashboardFrontendWords()

    /// The frontend's prefix the short keys leave out.
    public static let editorPrefix = "ui.panel.lovelace.editor."

    private static let table: [String: String] = {
        var table: [String: String] = [:]
        for line in DashboardFrontendWordsTable.english.split(separator: "\n") {
            guard let separator = line.firstIndex(of: "=") else {
                continue
            }
            table[String(line[..<separator])] = line[line.index(after: separator)...]
                .replacingOccurrences(of: "\\n", with: "\n")
        }
        return table
    }()

    private let lookup: @Sendable (String) -> String?

    /// - Parameter lookup: The user's words for a full key of the frontend's translations
    ///   (`ui.panel.lovelace.editor.card.tile.name`), `nil` where there are none.
    public init(lookup: @escaping @Sendable (String) -> String? = { _ in nil }) {
        self.lookup = lookup
    }

    /// The words kept under a key, `nil` when there are none: a setting without a description, say.
    public func optional(_ key: String, _ arguments: [String: String] = [:]) -> String? {
        let full = key.hasPrefix("ui.") ? key : Self.editorPrefix + key
        guard let text = lookup(full) ?? Self.table[key], !text.isEmpty else {
            return nil
        }
        return Self.filled(text, arguments)
    }

    /// The words kept under a key; the last part of the key, readable, when there are none.
    public func text(_ key: String, _ arguments: [String: String] = [:]) -> String {
        optional(key, arguments) ?? Self.readable(key)
    }

    static func readable(_ key: String) -> String {
        (key.split(separator: ".").last.map(String.init) ?? key)
            .replacingOccurrences(of: "_", with: " ")
            .leadingCapitalized
    }

    /// Fills in `{name}` and picks the branch of `{count, plural, one {…} other {…}}`.
    static func filled(_ text: String, _ arguments: [String: String]) -> String {
        var result = text
        let pattern = "\\{\\w+, plural,(\\s*(one|other) \\{[^}]*\\})+\\s*\\}"
        while let plural = result.range(of: pattern, options: .regularExpression) {
            let source = String(result[plural])
            let name = String(source.dropFirst().prefix { $0 != "," })
            let form = arguments[name] == "1" ? "one" : "other"
            let branch = source.range(of: "\(form) \\{[^}]*\\}", options: .regularExpression)
                .map { String(source[$0].dropFirst(form.count + 2).dropLast()) }
            // `#` is the number the branch was picked by.
            let filled = (branch ?? "").replacingOccurrences(of: "#", with: arguments[name] ?? "")
            result.replaceSubrange(plural, with: filled)
        }
        for (name, value) in arguments {
            result = result.replacingOccurrences(of: "{\(name)}", with: value)
        }
        // Two quotes write one in the frontend's message format.
        return result.replacingOccurrences(of: "''", with: "'")
    }
}
