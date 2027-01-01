import Foundation

/// A regular expression over a README, whose groups come as text.
struct MarketplaceReadmePattern: @unchecked Sendable {
    private let expression: NSRegularExpression?

    /// A pattern of this kit's own, so one that does not compile is a mistake the tests find.
    init(_ pattern: String, options: NSRegularExpression.Options = []) {
        expression = try? NSRegularExpression(pattern: pattern, options: options)
        assert(expression != nil, "Not a pattern: \(pattern)")
    }

    /// The groups of the first match, the whole of it first. A group that took no part is `nil`.
    func first(in text: String) -> [String?]? {
        let source = text as NSString
        return expression?.firstMatch(in: text, range: NSRange(location: 0, length: source.length))
            .map { Self.groups(of: $0, in: source) }
    }

    /// Every match, with where it is and its groups.
    func matches(in text: String) -> [(range: NSRange, groups: [String?])] {
        let source = text as NSString
        return (expression?.matches(in: text, range: NSRange(location: 0, length: source.length)) ?? [])
            .map { ($0.range, Self.groups(of: $0, in: source)) }
    }

    /// The text with every match replaced by what `replacement` makes of its groups.
    func replacing(in text: String, with replacement: ([String?]) -> String) -> String {
        let found = matches(in: text)
        guard !found.isEmpty else {
            return text
        }
        let source = text as NSString
        let result = NSMutableString(capacity: source.length)
        var position = 0
        for match in found {
            result.append(source.substring(with: NSRange(
                location: position,
                length: match.range.location - position
            )))
            result.append(replacement(match.groups))
            position = NSMaxRange(match.range)
        }
        result.append(source.substring(from: position))
        return result as String
    }

    private static func groups(of match: NSTextCheckingResult, in source: NSString) -> [String?] {
        (0 ..< match.numberOfRanges).map { index in
            let range = match.range(at: index)
            return range.location == NSNotFound ? nil : source.substring(with: range)
        }
    }
}
