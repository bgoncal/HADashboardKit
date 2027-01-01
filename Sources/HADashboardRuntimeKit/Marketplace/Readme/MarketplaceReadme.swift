import Foundation

/// A repository's README, as its page shows it (`markdownWithRepositoryContext` of `markdown.ts`):
/// without the sections it marks for the Marketplace to skip, and with references to issues, like
/// `#12`, linked to the repository.
public enum MarketplaceReadme {
    /// What stands in for code while the text around it changes. A README never has it.
    private static let codeMark = "\u{0}"
    /// What stands in for a link while references are looked for.
    private static let linkMark = "\u{E000}"

    private static let codePlaceholder = MarketplaceReadmePattern("\\x{0}([0-9]+)\\x{0}")
    private static let linkPlaceholder = MarketplaceReadmePattern("\\x{E000}([0-9]+)\\x{E000}")
    private static let backticks = MarketplaceReadmePattern("`+")
    private static let blankLines = MarketplaceReadmePattern("\\n\\s*\\n")
    private static let exclusion = MarketplaceReadmePattern(
        "<!--\\s*ha-marketplace:exclude-(start|end)\\s*-->"
    )

    // Each starts only where a link, a tag or an address can start, so a README with one long word
    // or many unclosed tags is not searched over and over again.
    private static let link = MarketplaceReadmePattern("!?\\[[^\\[\\]]*\\]\\([^()]*\\)")
    private static let bareAddress = MarketplaceReadmePattern(
        "(?<![a-z0-9+.-])[a-z][a-z0-9+.-]*://\\S+",
        options: .caseInsensitive
    )
    private static let tagOrEntity = MarketplaceReadmePattern(
        "<[a-z][^<>]*>|&#[0-9]+;",
        options: .caseInsensitive
    )
    private static let issueReference = MarketplaceReadmePattern(
        "(?:(?<![A-Za-z0-9_.-])[A-Za-z0-9_][A-Za-z0-9_.-]+/[A-Za-z0-9_][A-Za-z0-9_.-]+|(?<![A-Za-z0-9_]))"
            + "#[1-9][0-9]*(?![A-Za-z0-9_])"
    )

    /// The README as the frontend hands it to its Markdown, with addresses as they are.
    static func linked(_ readme: String, fullName: String) -> String {
        guard let masked = Masked(readme, prepareBlock: { $0.lines.joined(separator: "\n") }) else {
            return readme
        }
        return masked.restored(linkingIssues(in: withoutExcludedSections(masked.text), fullName: fullName))
    }

    /// The README in the Markdown the kit draws: links and images point into the repository, and
    /// what it writes in HTML or in a way the kit's Markdown does not read is said another way.
    public static func markdown(of details: MarketplaceRepositoryDetails) -> String {
        let readme = details.readme
        guard let masked = Masked(readme, prepareBlock: MarketplaceReadmeSimplifier.fenced) else {
            return readme
        }
        let shown = linkingIssues(
            in: withoutExcludedSections(masked.text),
            fullName: details.repository.fullName
        )
        let simplifier = MarketplaceReadmeSimplifier(addresses: MarketplaceReadmeAddresses(details))
        return masked.restored(simplifier.simplified(shown))
    }

    /// A README whose code was swapped for placeholders, so nothing in it changes.
    private struct Masked {
        let text: String
        private let code: [String]

        /// `nil` for a README that has the placeholders itself, which stays as it is.
        init?(_ readme: String, prepareBlock: (MarketplaceReadmeBlock) -> String) {
            guard !readme.contains(codeMark), !readme.contains(linkMark) else {
                return nil
            }
            var code: [String] = []
            func mask(_ text: String) -> String {
                code.append(text)
                return "\(codeMark)\(code.count - 1)\(codeMark)"
            }
            let lines = readme.replacingOccurrences(of: "\r\n", with: "\n")
            text = MarketplaceReadmeBlock.blocks(of: lines).map { block in
                block.isCode
                    ? mask(prepareBlock(block))
                    : maskingCodeSpans(in: block.lines.joined(separator: "\n"), mask: mask)
            }.joined(separator: "\n")
            self.code = code
        }

        func restored(_ text: String) -> String {
            codePlaceholder.replacing(in: text) { groups in
                groups[1].flatMap(Int.init).map { code[$0] } ?? ""
            }
        }
    }

    /// Code spans never cross a blank line, so a stray backtick stays in its paragraph.
    private static func maskingCodeSpans(in text: String, mask: (String) -> String) -> String {
        let source = text as NSString
        var result = ""
        var position = 0
        for gap in blankLines.matches(in: text) {
            result += maskingCodeSpans(inParagraph: source.substring(with: NSRange(
                location: position,
                length: gap.range.location - position
            )), mask: mask)
            result += source.substring(with: gap.range)
            position = NSMaxRange(gap.range)
        }
        return result + maskingCodeSpans(inParagraph: source.substring(from: position), mask: mask)
    }

    /// A code span closes at the next run of as many backticks.
    private static func maskingCodeSpans(inParagraph paragraph: String, mask: (String) -> String) -> String {
        let runs = backticks.matches(in: paragraph).map(\.range)
        // Found in one pass from the end, so a README full of backticks does not take ages.
        var nextOfLength = [Int?](repeating: nil, count: runs.count)
        var latestOfLength: [Int: Int] = [:]
        for index in runs.indices.reversed() {
            nextOfLength[index] = latestOfLength[runs[index].length]
            latestOfLength[runs[index].length] = index
        }

        let source = paragraph as NSString
        let result = NSMutableString()
        var position = 0
        var index = 0
        while index < runs.count {
            guard let closing = nextOfLength[index] else {
                index += 1
                continue
            }
            let start = runs[index].location
            let end = NSMaxRange(runs[closing])
            result.append(source.substring(with: NSRange(location: position, length: start - position)))
            result.append(mask(source.substring(with: NSRange(location: start, length: end - start))))
            position = end
            index = closing + 1
        }
        result.append(source.substring(from: position))
        return result as String
    }

    /// A section starts at `<!-- ha-marketplace:exclude-start -->` and runs to the next
    /// `<!-- ha-marketplace:exclude-end -->`, or to the end of the README without one.
    private static func withoutExcludedSections(_ text: String) -> String {
        let source = text as NSString
        var result = ""
        var position = 0
        var isExcluded = false
        for marker in exclusion.matches(in: text) {
            if marker.groups[1] == "start", !isExcluded {
                result += source.substring(with: NSRange(
                    location: position,
                    length: marker.range.location - position
                ))
                isExcluded = true
            } else if marker.groups[1] == "end", isExcluded {
                position = NSMaxRange(marker.range)
                isExcluded = false
            }
        }
        return isExcluded ? result : result + source.substring(from: position)
    }

    /// Links and addresses are set aside, a reference inside one is not an issue
    /// (`linkIssueReferences`).
    private static func linkingIssues(in text: String, fullName: String) -> String {
        var setAside: [String] = []
        func mask(_ groups: [String?]) -> String {
            setAside.append(groups[0] ?? "")
            return "\(linkMark)\(setAside.count - 1)\(linkMark)"
        }

        // A badge is a link around an image, so the inner one goes first.
        var masked = repeated(text) { link.replacing(in: $0, with: mask) }
        // Before the addresses, one in a tag would take the end of the tag with it.
        masked = tagOrEntity.replacing(in: masked, with: mask)
        masked = bareAddress.replacing(in: masked, with: mask)

        let linked = issueReference.replacing(in: masked) { groups in
            let reference = groups[0] ?? ""
            let parts = reference.components(separatedBy: "#")
            let repository = parts[0].isEmpty ? fullName : parts[0]
            return "[\(reference)](https://github.com/\(repository)/issues/\(parts[1]))"
        }
        return repeated(linked) { text in
            linkPlaceholder.replacing(in: text) { groups in
                groups[1].flatMap(Int.init).map { setAside[$0] } ?? ""
            }
        }
    }

    /// Changes a text again and again until nothing is left to change.
    private static func repeated(_ text: String, _ change: (String) -> String) -> String {
        var text = text
        while true {
            let changed = change(text)
            guard changed != text else {
                return text
            }
            text = changed
        }
    }
}
