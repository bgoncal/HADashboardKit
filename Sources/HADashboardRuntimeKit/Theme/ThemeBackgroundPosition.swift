import Foundation

/// A CSS `background-position`, as the share of the page across and down it is at.
public struct ThemeBackgroundPosition: Equatable, Hashable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public static let center = ThemeBackgroundPosition(x: 0.5, y: 0.5)

    /// Reads up to two keywords or percentages: `center`, `top left`, `50% 0%`. What is not said is
    /// in the middle. `nil` for anything else, lengths among them.
    init?(words: [String]) {
        guard (1 ... 2).contains(words.count) else {
            return nil
        }
        var x: Double?
        var y: Double?
        for (index, word) in words.enumerated() {
            switch word.lowercased() {
            case "left" where x == nil: x = 0
            case "right" where x == nil: x = 1
            case "top" where y == nil: y = 0
            case "bottom" where y == nil: y = 1
            case "center": continue
            case let value where value.hasSuffix("%"):
                guard let share = Double(value.dropLast()).map({ $0 / 100 }), share.isFinite else {
                    return nil
                }
                // The first percentage is across, unless across has been said.
                if x == nil, index == 0 {
                    x = share
                } else if y == nil {
                    y = share
                } else {
                    return nil
                }
            default: return nil
            }
        }
        self.init(x: x ?? 0.5, y: y ?? 0.5)
    }
}
