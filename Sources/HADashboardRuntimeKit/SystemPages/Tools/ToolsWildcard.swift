import Foundation

/// A filter the developer tools read as the frontend's `wildcardRegExp` does: the text found
/// anywhere, whatever its case, a `*` standing for anything.
public struct ToolsWildcard: Sendable {
    private let expression: NSRegularExpression?
    private let text: String

    public init(_ text: String) {
        self.text = text
        let pattern = NSRegularExpression.escapedPattern(for: text).replacingOccurrences(of: "\\*", with: ".*")
        self.expression = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }

    /// Whether the filter is found in a text; `*` does not match across lines.
    public func matches(_ candidate: String) -> Bool {
        guard let expression else {
            return candidate.localizedCaseInsensitiveContains(text)
        }
        return expression.firstMatch(in: candidate, range: NSRange(candidate.startIndex..., in: candidate)) != nil
    }
}
