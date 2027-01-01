import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The cases of the frontend's `markdown.test.ts`.
struct MarketplaceReadmeTests {
    private static let issues = "https://github.com/owner/repo/issues"
    private static let start = "<!-- ha-marketplace:exclude-start -->"
    private static let end = "<!-- ha-marketplace:exclude-end -->"

    private func linked(_ readme: String) -> String {
        MarketplaceReadme.linked(readme, fullName: "owner/repo")
    }

    @Test(arguments: [
        "`<img src=\"images/card.png\">`",
        "[site](https://example.com/page)",
        "```\ncolor: #123456;\n[setup](docs/setup.md)\n```",
        "~~~\nFixed in #12.\n~~~",
        "```yaml\ncolor: '#123456'\n```",
        "> ```yaml\n> color: '#123456'\n> ```",
        "> ~~~\n> color: '#123456'\n> ~~~",
        "> Like this:\n>\n>     color: '#123456'",
        "````\n```\n#12\n```\n````",
        "Use `` a`#12 `` here.",
        "[guide](guide.md) [website](https://example.com)",
        "Fixed [#123](https://github.com/owner/repo/issues/123).",
        "&#123; <img alt=\"#12\" src=\"https://example.com/a.png\">",
        "See https://example.com/page#123 for details.",
        "Configuration:\n\n    color: '#123456'\n    value: 1\n",
        "[![#12](badge.svg)](docs/setup.md#12)",
        "- Configure the card:\n\n      color: '#123456'",
        "1. Install\n   - Add:\n\n         color: '#123456'",
        "- Item\n\nText\n\n    color: '#123456'",
        "Wrap it in `\(start)` to hide it:\n\n```md\n\(start)\nInstallation\n\(end)\n```",
        "- ```md\n  \(start)\n  ```\n- Shown",
        "- a\n  - b\n\n    ~~~md\n    \(start)\n    ~~~\n\nShown",
        "- ~~~md\n\t  ~~~\n  \(start)\n  ~~~\n\nShown",
        "Private \u{E000}0\u{E000} and \u{0}1\u{0} characters #12",
    ])
    func keepsCodeLinksAndTagsAsWritten(_ readme: String) {
        #expect(linked(readme) == readme)
    }

    @Test(arguments: [
        ("Fixed in #12.", "Fixed in [#12](\(issues)/12)."),
        ("See other/project#3.", "See [other/project#3](https://github.com/other/project/issues/3)."),
        ("A ` and #12.", "A ` and [#12](\(issues)/12)."),
        ("Use `#12` as in #12.", "Use `#12` as in [#12](\(issues)/12)."),
        ("Before #1.\n```\n#12\n[setup](docs/setup.md)", "Before [#1](\(issues)/1).\n```\n#12\n[setup](docs/setup.md)"),
        ("See #1.\n```\n#12\n```\nSee #2.", "See [#1](\(issues)/1).\n```\n#12\n```\nSee [#2](\(issues)/2)."),
        (
            "- Changes\n\n    Fixed #12, see [setup](docs/setup.md)",
            "- Changes\n\n    Fixed [#12](\(issues)/12), see [setup](docs/setup.md)"
        ),
        ("Color #0 and a#12 and #12b", "Color #0 and a#12 and #12b"),
        ("One.\r\nSee #1.", "One.\nSee [#1](\(issues)/1)."),
    ])
    func linksIssueReferences(_ readme: String, _ expected: String) {
        #expect(linked(readme) == expected)
    }

    @Test(arguments: [
        (
            "# Card\n\n\(start)\n## Installation\n\nSee #12.\n\(end)\n\n## Configuration",
            "# Card\n\n\n\n## Configuration"
        ),
        ("Shown\n\(start)\nhidden\n\nstill hidden", "Shown\n"),
        ("-      ```\n\(start)\nhidden\n\(end)", "-      ```\n"),
    ])
    func leavesOutSectionsMarkedToSkip(_ readme: String, _ expected: String) {
        #expect(linked(readme) == expected)
    }

    @Test(arguments: [
        String(repeating: "a", count: 100_000),
        String(repeating: "a.", count: 50000),
        String(repeating: "<a ", count: 30000),
        String(repeating: "[a](", count: 30000),
        String(repeating: "a", count: 100_000) + ":",
        String(repeating: "`a` ", count: 80000),
        String(repeating: "<!-- x ", count: 30000),
    ])
    func keepsUpWithHugeReadmes(_ readme: String) {
        let start = Date()
        #expect(linked(readme) == readme)
        _ = MarketplaceReadme.markdown(of: details(readme))
        // Looking through the rest of it again from every position takes minutes.
        #expect(Date().timeIntervalSince(start) < 20)
    }

    private static let raw = "https://raw.githubusercontent.com/owner/repo/v1.0.0"
    private static let documents = "https://github.com/owner/repo/blob/v1.0.0"

    private func details(_ readme: String) -> MarketplaceRepositoryDetails {
        MarketplaceRepositoryDetails(
            repository: MarketplaceRepository(
                id: "42",
                name: "Card",
                fullName: "owner/repo",
                type: .plugin,
                availableVersion: "v1.0.0"
            ),
            readme: readme
        )
    }

    @Test(arguments: [
        ("[setup](docs/setup.md)", "[setup](\(documents)/docs/setup.md)"),
        ("![Card](images/card.png \"A card\")", "![Card](\(raw)/images/card.png)"),
        ("[top](#installation) [mail](mailto:me@example.com)", "top [mail](mailto:me@example.com)"),
        ("[![Badge](a.svg)](https://example.com)", "[![Badge](\(raw)/a.svg)](https://example.com)"),
        (
            "[Docs][docs] and [docs]\n\n[docs]: docs/a.md",
            "[Docs](\(documents)/docs/a.md) and [docs](\(documents)/docs/a.md)\n\n"
        ),
        ("[![Badge][badge]][docs]\n[badge]: a.svg\n[docs]: a.md", "[![Badge](\(raw)/a.svg)](\(documents)/a.md)\n\n"),
        ("- [ ] To do\n- [x] Done", "- [ ] To do\n- [x] Done"),
    ])
    func pointsLinksIntoTheRepository(_ readme: String, _ expected: String) {
        #expect(MarketplaceReadme.markdown(of: details(readme)) == expected)
    }

    @Test(arguments: [
        ("One<!-- hidden --> two", "One two"),
        ("<h2 align=\"center\">\n  My card\n</h2>", "\n\n## My card\n\n"),
        ("See <a href=\"docs/a.md\">the\n docs</a>.", "See [the docs](\(documents)/docs/a.md)."),
        ("<img src='a.png' width=\"40\" alt=\"A card\">", "![A card](\(raw)/a.png)"),
        ("<b>Bold</b> and <em>this</em>", "**Bold** and *this*"),
        ("One<br/>two", "One\n\ntwo"),
        ("| a<br>b | c |", "| a b | c |"),
        ("<details><summary>More</summary>Text</details>", "\n\n\n\n**More**\n\nText\n\n"),
        ("Keep `<b>` and <kbd>Esc</kbd>", "Keep `<b>` and Esc"),
        ("a < b and c > d", "a < b and c > d"),
        ("Stray </a> end", "Stray  end"),
        ("Salt &amp; pepper&nbsp;&lt;3 &unknown;", "Salt & pepper\u{A0}<3 &unknown;"),
    ])
    func saysHTMLInMarkdown(_ readme: String, _ expected: String) {
        #expect(MarketplaceReadme.markdown(of: details(readme)) == expected)
    }

    @Test(arguments: [
        ("Title\n=====\nText", "# Title\nText"),
        ("Title\n---\nText", "## Title\nText"),
        ("Text\n\n---\n\nMore", "Text\n\n---\n\nMore"),
        ("- one\n  goes on\n- two", "- one goes on\n- two"),
        ("| a | b |\n|---|---|\n| 1 | 2 |", "| a | b |\n|---|---|\n| 1 | 2 |"),
        ("> [!WARNING]\n> Careful", "> **Warning**\n> \n> Careful"),
        ("Like:\n\n    a: 1\n      b: 2\n\nText", "Like:\n\n```\na: 1\n  b: 2\n```\n\nText"),
        ("- Add\n  ```yaml\n  a: 1\n  ```", "- Add\n```yaml\na: 1\n```"),
    ])
    func saysTheRestTheWayTheKitReadsIt(_ readme: String, _ expected: String) {
        #expect(MarketplaceReadme.markdown(of: details(readme)) == expected)
    }

    @Test func keepsAReadmeWithPlaceholdersAsItIs() {
        let readme = "\u{0}1\u{0} <b>bold</b>"
        #expect(MarketplaceReadme.markdown(of: details(readme)) == readme)
    }

    @Test(arguments: MarketplaceReadmeTag.allCases)
    func everyTagIsKnownByItsName(_ tag: MarketplaceReadmeTag) {
        #expect(MarketplaceReadmeTag(tag.rawValue.uppercased()) == tag)
    }

    @Test func otherTagsAreUnknown() {
        #expect(MarketplaceReadmeTag("kbd") == .unknown)
    }
}
