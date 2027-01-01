import Foundation

/// A character a README writes by its HTML name.
enum MarketplaceReadmeEntity: String, CaseIterable, Sendable {
    case ampersand = "amp"
    case apostrophe = "apos"
    case apostropheNumber = "#39"
    case copyright = "copy"
    case greaterThan = "gt"
    case lessThan = "lt"
    case nonBreakingSpace = "nbsp"
    case quotationMark = "quot"

    var character: String {
        switch self {
        case .ampersand: "&"
        case .apostrophe, .apostropheNumber: "'"
        case .copyright: "\u{A9}"
        case .greaterThan: ">"
        case .lessThan: "<"
        case .nonBreakingSpace: "\u{A0}"
        case .quotationMark: "\""
        }
    }
}
