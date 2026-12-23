import Foundation

/// A CSS `backdrop-filter`: what a surface does to what is behind it, one function after another.
public struct ThemeBackdropFilter: Equatable, Hashable, Sendable {
    /// One function of the filter. The amounts are fractions: 1 leaves the picture as it is.
    public enum Step: Equatable, Hashable, Sendable {
        /// The standard deviation of the blur, in points.
        case blur(Double)
        case brightness(Double)
        case contrast(Double)
        case saturate(Double)
    }

    /// Empty for `none`.
    public var steps: [Step]

    public init(steps: [Step]) {
        self.steps = steps
    }

    /// Reads a `backdrop-filter` value with its `var()`s already followed. `nil` when any of its
    /// functions cannot be read or is none of these four, so that what draws it filters nothing
    /// rather than half of what the theme says.
    public init?(css: String) {
        let value = css.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.lowercased() == "none" {
            self.init(steps: [])
            return
        }
        let steps = ThemeCSSList.split(value, at: " ").map(Self.step)
        guard !steps.isEmpty, !steps.contains(nil) else {
            return nil
        }
        self.init(steps: steps.compactMap { $0 })
    }

    private static func step(_ text: String) -> Step? {
        if let argument = ThemeCSSList.arguments(of: "blur", in: text) {
            // `blur()` is no blur, and one cannot be negative.
            return argument.isEmpty ? .blur(0) : radius(argument).flatMap { $0 >= 0 ? .blur($0) : nil }
        }
        let functions: [(String, (Double) -> Step)] = [
            ("brightness", Step.brightness), ("contrast", Step.contrast), ("saturate", Step.saturate),
        ]
        for (name, step) in functions {
            if let argument = ThemeCSSList.arguments(of: name, in: text) {
                return argument.isEmpty ? step(1) : amount(argument).map(step)
            }
        }
        return nil
    }

    /// A length, or the product of one with numbers: `calc(2 * 4px)`, which is how a theme counts
    /// in the frontend's spacing.
    private static func radius(_ text: String) -> Double? {
        guard let product = ThemeCSSList.arguments(of: "calc", in: text) else {
            return ThemeLength.points(css: text)
        }
        var length: Double?
        var factor = 1.0
        for part in ThemeCSSList.split(product, at: "*") {
            if let number = ThemeLength.number(part) {
                factor *= number
            } else if length == nil, let points = ThemeLength.points(css: part) {
                length = points
            } else {
                return nil
            }
        }
        return length.map { $0 * factor }
    }

    /// `1.25` or `125%`. It cannot be negative.
    private static func amount(_ text: String) -> Double? {
        let amount = text.hasSuffix("%")
            ? ThemeLength.number(text.dropLast()).map { $0 / 100 }
            : ThemeLength.number(text)
        return amount.flatMap { $0 >= 0 ? $0 : nil }
    }
}
