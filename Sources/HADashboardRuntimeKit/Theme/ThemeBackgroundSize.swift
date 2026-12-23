import Foundation

/// The CSS `background-size`s that can be drawn.
public enum ThemeBackgroundSize: Equatable, Hashable, Sendable, CaseIterable {
    case auto
    case cover
    case contain
    /// `100% 100%`: the page's own size.
    case stretch

    init?(words: [String]) {
        switch words.map({ $0.lowercased() }) {
        case ["auto"], ["auto", "auto"]: self = .auto
        case ["cover"]: self = .cover
        case ["contain"]: self = .contain
        case ["100%", "100%"]: self = .stretch
        default: return nil
        }
    }
}
