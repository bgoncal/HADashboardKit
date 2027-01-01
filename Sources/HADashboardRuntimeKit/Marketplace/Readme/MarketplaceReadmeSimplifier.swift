import Foundation

/// Rewrites what a README says in HTML, or in Markdown the kit's own does not read, in Markdown it
/// does. Code was taken out before, so none of it changes.
struct MarketplaceReadmeSimplifier {
    let addresses: MarketplaceReadmeAddresses

    private static let tag = MarketplaceReadmePattern(
        "<(/?)([a-z][a-z0-9]*)(?=[\\s/>])([^<>]*)>",
        options: .caseInsensitive
    )
    private static let attribute = MarketplaceReadmePattern(
        "([a-z-]+)\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s\"'>]+))",
        options: .caseInsensitive
    )
    private static let definition = MarketplaceReadmePattern(
        "^ {0,3}\\[([^\\[\\]^][^\\[\\]]*)\\]:[ \\t]*<?([^\\s<>]+)>?[ \\t]*(?:[\"'(].*)?$",
        options: .anchorsMatchLines
    )
    private static let badgeReference = MarketplaceReadmePattern(
        "\\[(!\\[[^\\[\\]]*\\](?:\\([^()]*\\)|\\[[^\\[\\]]*\\]))\\]\\[([^\\[\\]]+)\\]"
    )
    private static let reference = MarketplaceReadmePattern("(!?)\\[([^\\[\\]]*)\\](?:\\[([^\\[\\]]*)\\])?(?![(:])")
    private static let anchorLink = MarketplaceReadmePattern("(?<!!)\\[([^\\[\\]]*)\\]\\(#[^()]*\\)")
    private static let destination = MarketplaceReadmePattern(
        "\\]\\(\\s*<?([^()\\s<>]+(?:\\([^()\\s]*\\)[^()\\s<>]*)*)>?(?:\\s+(?:\"[^\"]*\"|'[^']*'))?\\s*\\)"
    )
    private static let alert = MarketplaceReadmePattern(
        "^( *> ?)\\[!([a-z]+)\\][ \\t]*$",
        options: [.anchorsMatchLines, .caseInsensitive]
    )
    private static let underline = MarketplaceReadmePattern("^ {0,3}(=+|-{2,})[ \\t]*$")
    private static let codeBlock = MarketplaceReadmePattern("^\\s*\\x{0}[0-9]+\\x{0}\\s*$")
    private static let entity = MarketplaceReadmePattern("&([a-z]+|#39);", options: .caseInsensitive)
    private static let whitespace = MarketplaceReadmePattern("\\s+")

    func simplified(_ text: String) -> String {
        var text = withoutHTML(Self.withoutComments(text))
        text = Self.resolvingReferences(in: text)
        text = Self.anchorLink.replacing(in: text) { $0[1] ?? "" }
        text = Self.destination.replacing(in: text) { "](\(addresses.resolved($0[1] ?? "")))" }
        text = Self.alert.replacing(in: text) { "\($0[1] ?? "")**\(($0[2] ?? "").capitalized)**\n\($0[1] ?? "")" }
        text = Self.entity.replacing(in: text) { groups in
            groups[1].flatMap { MarketplaceReadmeEntity(rawValue: $0.lowercased())?.character } ?? groups[0] ?? ""
        }
        return Self.joiningLines(of: text)
    }

    /// Code with the fence the kit's Markdown knows it by, and without what indents all of it.
    static func fenced(_ block: MarketplaceReadmeBlock) -> String {
        switch block.kind {
        case .text:
            return block.lines.joined(separator: "\n")
        case let .fenced(indentation):
            return block.lines.map { MarketplaceReadmeBlock.withoutIndentation($0, columns: indentation) }
                .joined(separator: "\n")
        case let .indented(indentation):
            let fence = "```"
            // A quote's code keeps its markers, which is how the quote goes on.
            guard block.lines.first?.hasPrefix(" ") == true || block.lines.first?.hasPrefix("\t") == true else {
                return block.lines.joined(separator: "\n")
            }
            var lines = block.lines.map { MarketplaceReadmeBlock.withoutIndentation($0, columns: indentation) }
            while lines.last?.allSatisfy(\.isWhitespace) == true {
                lines.removeLast()
            }
            return ([fence] + lines + [fence, ""]).joined(separator: "\n")
        }
    }

    // MARK: - HTML

    private static func withoutComments(_ text: String) -> String {
        guard text.contains("<!--") else {
            return text
        }
        var result = ""
        var rest = Substring(text)
        while let start = rest.range(of: "<!--"), let end = rest[start.upperBound...].range(of: "-->") {
            result += rest[..<start.lowerBound]
            rest = rest[end.upperBound...]
        }
        return result + rest
    }

    /// A tag that is still open, with where what it holds starts.
    private struct OpenTag {
        let tag: MarketplaceReadmeTag
        let start: Int
        let address: String?
    }

    private func withoutHTML(_ text: String) -> String {
        let found = Self.tag.matches(in: text)
        guard !found.isEmpty else {
            return text
        }
        let source = text as NSString
        let result = NSMutableString(capacity: source.length)
        var open: [OpenTag] = []
        var position = 0
        for match in found {
            result.append(source.substring(with: NSRange(
                location: position,
                length: match.range.location - position
            )))
            position = NSMaxRange(match.range)
            let tag = MarketplaceReadmeTag(match.groups[2] ?? "")
            if match.groups[1] == "/" {
                Self.close(tag, in: result, open: &open)
            } else {
                Self.open(tag, attributes: Self.attributes(of: match.groups[3] ?? ""), in: result, open: &open)
            }
        }
        result.append(source.substring(from: position))
        return result as String
    }

    private static func open(
        _ tag: MarketplaceReadmeTag,
        attributes: [String: String],
        in result: NSMutableString,
        open: inout [OpenTag]
    ) {
        switch tag {
        case .img:
            result.append(attributes["src"].map { "![\(attributes["alt"] ?? "")](\($0))" } ?? "")
        case .br:
            // A line of a table cannot break, any other text goes on in the next paragraph.
            let lineBreak = result.range(of: "\n", options: .backwards)
            let line = result.substring(from: lineBreak.location == NSNotFound ? 0 : NSMaxRange(lineBreak))
            result.append(line.contains("|") || open.contains { $0.tag.isOneLine } ? " " : "\n\n")
        default:
            result.append(tag.opening)
            if tag.isOneLine {
                open.append(OpenTag(tag: tag, start: result.length, address: attributes["href"]))
            }
        }
    }

    private static func close(_ tag: MarketplaceReadmeTag, in result: NSMutableString, open: inout [OpenTag]) {
        guard tag.isOneLine else {
            result.append(tag.closing)
            return
        }
        // One that closes what never opened says nothing.
        guard let index = open.lastIndex(where: { $0.tag == tag }) else {
            return
        }
        let opened = open[index]
        open.removeSubrange(index...)
        let held = NSRange(location: opened.start, length: result.length - opened.start)
        let text = whitespace.replacing(in: result.substring(with: held)) { _ in " " }
            .trimmingCharacters(in: .whitespaces)
        if tag == .a {
            let link = opened.address.map { text.isEmpty ? "" : "[\(text)](\($0))" }
            result.replaceCharacters(in: held, with: link ?? text)
        } else {
            result.replaceCharacters(in: held, with: text)
            result.append(tag.closing)
        }
    }

    private static func attributes(of text: String) -> [String: String] {
        attribute.matches(in: text).reduce(into: [:]) { result, match in
            guard let name = match.groups[1]?.lowercased() else {
                return
            }
            result[name] = match.groups[2] ?? match.groups[3] ?? match.groups[4]
        }
    }

    // MARK: - Links

    /// Puts the addresses a README keeps at its end where its links name them.
    private static func resolvingReferences(in text: String) -> String {
        var addresses: [String: String] = [:]
        let withoutDefinitions = definition.replacing(in: text) { groups in
            let label = (groups[1] ?? "").lowercased()
            addresses[label] = addresses[label] ?? groups[2]
            return ""
        }
        guard !addresses.isEmpty else {
            return text
        }
        // A badge is a link around an image, so the outer one goes first.
        let badges = badgeReference.replacing(in: withoutDefinitions) { groups in
            addresses[(groups[2] ?? "").lowercased()].map { "[\(groups[1] ?? "")](\($0))" } ?? groups[0] ?? ""
        }
        return reference.replacing(in: badges) { groups in
            let text = groups[2] ?? ""
            let label = groups[3].flatMap { $0.isEmpty ? nil : $0 } ?? text
            return addresses[label.lowercased()].map { "\(groups[1] ?? "")[\(text)](\($0))" } ?? groups[0] ?? ""
        }
    }

    // MARK: - Lines

    /// Puts a list item written over several lines on one, and a heading underlined with `===` or
    /// `---` behind its hashes: the kit's Markdown reads both by the line.
    private static func joiningLines(of text: String) -> String {
        var result: [String] = []
        for line in text.components(separatedBy: "\n") {
            guard let previous = result.last, !isBlank(previous), !isBlank(line) else {
                result.append(line)
                continue
            }
            if let level = underline.first(in: line)?[1], !startsBlock(previous) {
                result[result.count - 1] = (level.hasPrefix("=") ? "# " : "## ")
                    + previous.trimmingCharacters(in: .whitespaces)
                continue
            }
            if MarketplaceReadmeBlock.isListItem(previous), !startsBlock(line) {
                result[result.count - 1] = previous + " " + line.trimmingCharacters(in: .whitespaces)
                continue
            }
            result.append(line)
        }
        return result.joined(separator: "\n")
    }

    private static func isBlank(_ line: String) -> Bool {
        line.allSatisfy(\.isWhitespace)
    }

    private static func startsBlock(_ line: String) -> Bool {
        let trimmed = line.drop { $0 == " " }
        return trimmed.hasPrefix("#") || trimmed.hasPrefix(">") || trimmed.hasPrefix("|")
            || underline.first(in: line) != nil
            || MarketplaceReadmeBlock.isListItem(line)
            || codeBlock.first(in: line) != nil
    }
}
