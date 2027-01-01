import Foundation

/// The HTML tags READMEs use around their Markdown, by what the kit draws for them.
enum MarketplaceReadmeTag: String, CaseIterable {
    case a, img
    case br, hr
    case h1, h2, h3, h4, h5, h6
    case p, div, center, section, picture, details, table, tr, ul, ol, dl, blockquote
    case summary
    case li, td, th
    case b, strong, i, em, s, del
    /// Any other tag, which goes while what is inside it stays.
    case unknown

    init(_ name: String) {
        self = MarketplaceReadmeTag(rawValue: name.lowercased()) ?? .unknown
    }

    /// The Markdown that says the same where the tag opens.
    var opening: String {
        switch self {
        case .hr: "\n\n---\n\n"
        case .h1: "\n\n# "
        case .h2: "\n\n## "
        case .h3: "\n\n### "
        case .h4: "\n\n#### "
        case .h5: "\n\n##### "
        case .h6: "\n\n###### "
        case .p, .div, .center, .section, .picture, .details, .table, .tr, .ul, .ol, .dl, .blockquote: "\n\n"
        case .summary: "\n\n**"
        case .li: "\n- "
        case .td, .th: " "
        case .b, .strong: "**"
        case .i, .em: "*"
        case .s, .del: "~~"
        case .a, .img, .br, .unknown: ""
        }
    }

    /// The Markdown that says the same where the tag closes.
    var closing: String {
        switch self {
        case .h1, .h2, .h3, .h4, .h5, .h6, .p, .div, .center, .section, .picture, .details, .table, .tr, .ul,
             .ol, .dl, .blockquote: "\n\n"
        case .summary: "**\n\n"
        case .li: "\n"
        case .b, .strong: "**"
        case .i, .em: "*"
        case .s, .del: "~~"
        case .a, .img, .br, .hr, .td, .th, .unknown: ""
        }
    }

    /// Whether what it holds is one line of Markdown, however many the HTML takes.
    var isOneLine: Bool {
        switch self {
        case .a, .h1, .h2, .h3, .h4, .h5, .h6, .summary, .li, .b, .strong, .i, .em, .s, .del: true
        case .img, .br, .hr, .p, .div, .center, .section, .picture, .details, .table, .tr, .ul, .ol, .dl,
             .blockquote, .td, .th, .unknown: false
        }
    }
}
