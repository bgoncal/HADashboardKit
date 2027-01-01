import Foundation

/// A run of a README's lines that are all code, or all not (`splitCodeBlocks` of `markdown.ts`).
struct MarketplaceReadmeBlock: Equatable {
    enum Kind: Equatable {
        case text
        /// Between fences, which are among its lines, indented as the list item it is in.
        case fenced(indentation: Int)
        /// Indented past the text around it, by this much.
        case indented(indentation: Int)
    }

    var kind: Kind
    var lines: [String]

    var isCode: Bool { kind != .text }

    private static let indentedCode = 4
    /// A backtick fence cannot have a backtick after it, a tilde fence can.
    private static let fenceOpening = MarketplaceReadmePattern("^ {0,3}(?:(`{3,})[^`]*|(~{3,}).*)$")
    private static let fenceClosing = MarketplaceReadmePattern("^ {0,3}(`{3,}|~{3,})\\s*$")
    private static let listItem = MarketplaceReadmePattern("^( *)([-*+]|[0-9]{1,9}[.)])( +|$)")
    /// A quote holds Markdown too, its markers are not part of what it holds.
    private static let quoteMarkers = MarketplaceReadmePattern("^(?: {0,3}> ?)+")

    static func blocks(of text: String) -> [MarketplaceReadmeBlock] {
        var blocks: [MarketplaceReadmeBlock] = []
        // An unclosed fence runs to the end of the document, as in CommonMark.
        var fence: String?
        // A fence in a list item is indented like the text of the item.
        var fenceIndentation = 0
        var isIndented = false
        var isPreviousBlank = true
        // Where the text of the list item starts, its code is indented past that.
        var listContent = 0

        for line in text.components(separatedBy: "\n") {
            let content = line.contains(">") ? quoteMarkers.replacing(in: line) { _ in "" } : line
            if let opened = fence {
                blocks[blocks.count - 1].lines.append(line)
                if closes(opened, withoutIndentation(content, columns: fenceIndentation)) {
                    fence = nil
                }
                continue
            }

            let isBlank = content.allSatisfy(\.isWhitespace)
            let width = isBlank ? 0 : indentation(of: content)
            let isCode = !isBlank && width >= listContent + indentedCode
            let item = isCode ? nil : ListItem(content)
            if let item {
                listContent = item.content
            } else if !isBlank, width < listContent {
                listContent = 0
            }

            // Indented code runs on over blank lines, until a line is not indented.
            if isIndented, isBlank || isCode {
                blocks[blocks.count - 1].lines.append(line)
                isPreviousBlank = isBlank
                continue
            }
            isIndented = false

            // It cannot interrupt a paragraph, a blank line comes before it.
            if isCode, isPreviousBlank {
                isIndented = true
                blocks.append(MarketplaceReadmeBlock(
                    kind: .indented(indentation: listContent + indentedCode),
                    lines: [line]
                ))
                isPreviousBlank = false
                continue
            }
            isPreviousBlank = isBlank

            // A fence can open on the line of a list marker, after the marker and its spacing.
            let opening = item.map { withoutIndentation($0.rest, columns: $0.spacing) }
                ?? withoutIndentation(content, columns: listContent)
            if let groups = fenceOpening.first(in: opening), let run = groups[1] ?? groups[2] {
                fence = run
                fenceIndentation = listContent
                blocks.append(MarketplaceReadmeBlock(kind: .fenced(indentation: listContent), lines: [line]))
                continue
            }

            if blocks.last?.kind != .text {
                blocks.append(MarketplaceReadmeBlock(kind: .text, lines: []))
            }
            blocks[blocks.count - 1].lines.append(line)
        }
        return blocks
    }

    /// Whether a line starts an item of a list.
    static func isListItem(_ line: String) -> Bool {
        listItem.first(in: String(line.drop { $0 == " " })) != nil
    }

    /// The marker of a list item and where its text starts.
    private struct ListItem {
        /// The column its text starts at.
        let content: Int
        /// The columns between its marker and its text.
        let spacing: Int
        /// The line past its marker.
        let rest: String

        init?(_ line: String) {
            guard let groups = MarketplaceReadmeBlock.listItem.first(in: line),
                  let before = groups[1], let marker = groups[2], let after = groups[3] else {
                return nil
            }
            // More than four spaces after the marker start code, one of them belongs to it.
            spacing = after.isEmpty || after.count > 4 ? 1 : after.count
            content = before.count + marker.count + spacing
            rest = String(line.dropFirst(before.count + marker.count))
        }
    }

    private static func closes(_ fence: String, _ line: String) -> Bool {
        guard let run = fenceClosing.first(in: line)?[1] else {
            return false
        }
        return run.first == fence.first && run.count >= fence.count
    }

    /// A tab moves on to the next multiple of four, as in CommonMark.
    private static func indentation(of line: String) -> Int {
        var width = 0
        for character in line {
            guard let next = advanced(width, by: character) else {
                break
            }
            width = next
        }
        return width
    }

    /// The line past up to `columns` of indentation. The columns of a tab past that are kept.
    static func withoutIndentation(_ line: String, columns: Int) -> String {
        var width = 0
        var rest = Substring(line)
        while width < columns, let character = rest.first, let next = advanced(width, by: character) {
            width = next
            rest = rest.dropFirst()
        }
        return String(repeating: " ", count: max(0, width - columns)) + rest
    }

    private static func advanced(_ width: Int, by character: Character) -> Int? {
        switch character {
        case " ": width + 1
        case "\t": width + 4 - width % 4
        default: nil
        }
    }
}
