import Foundation

/// One shadow of a CSS `box-shadow`: where it falls, how far it blurs and spreads, its colour, and
/// whether it is drawn inside the box.
public struct ThemeShadow: Equatable, Hashable, Sendable {
    public var x: Double
    public var y: Double
    public var blur: Double
    public var spread: Double
    public var color: ThemeColor
    public var isInset: Bool

    public init(x: Double, y: Double, blur: Double = 0, spread: Double = 0, color: ThemeColor, isInset: Bool = false) {
        self.x = x
        self.y = y
        self.blur = blur
        self.spread = spread
        self.color = color
        self.isInset = isInset
    }

    /// Reads a `box-shadow` value with its `var()`s already followed: `none` is no shadow at all,
    /// and otherwise each comma-separated shadow is two to four lengths, a colour and an optional
    /// `inset`, in any order the browser takes. `nil` when any of them cannot be read, so that
    /// what draws it keeps its own shadow rather than half of the theme's.
    public static func list(css: String) -> [ThemeShadow]? {
        let value = css.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.lowercased() == "none" {
            return []
        }
        let shadows = split(value, at: ",").map(shadow)
        guard !shadows.isEmpty, !shadows.contains(nil) else {
            return nil
        }
        return shadows.compactMap { $0 }
    }

    private static func shadow(_ text: String) -> ThemeShadow? {
        var lengths: [Double] = []
        var color: ThemeColor?
        var isInset = false
        for part in split(text, at: " ") {
            if part.lowercased() == "inset" {
                guard !isInset else {
                    return nil
                }
                isInset = true
            } else if let length = ThemeLength.points(css: part) {
                lengths.append(length)
            } else if color == nil, let read = ThemeColor(css: part) {
                color = read
            } else {
                return nil
            }
        }
        // Two to four lengths: the offsets, then the blur, which cannot be negative, then the spread.
        let blur = lengths.count > 2 ? lengths[2] : 0
        guard (2 ... 4).contains(lengths.count), blur >= 0, let color else {
            return nil
        }
        return ThemeShadow(
            x: lengths[0],
            y: lengths[1],
            blur: blur,
            spread: lengths.count > 3 ? lengths[3] : 0,
            color: color,
            isInset: isInset
        )
    }

    /// Splits at a separator outside parentheses, so that `rgba(0, 0, 0, 0.2)` stays whole.
    private static func split(_ text: String, at separator: Character) -> [String] {
        var parts: [String] = []
        var current = ""
        var depth = 0
        for character in text {
            switch character {
            case "(": depth += 1
            case ")": depth -= 1
            default: break
            }
            if depth == 0, character == separator || (separator == " " && character.isWhitespace) {
                parts.append(current)
                current = ""
            } else {
                current.append(character)
            }
        }
        parts.append(current)
        return parts.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }
}
