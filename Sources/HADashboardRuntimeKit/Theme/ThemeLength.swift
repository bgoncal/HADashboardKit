import Foundation

/// A length a theme variable resolves to, in points: `18px`, `0.5px`, `0`, and `1.5rem` or `1em`
/// at the frontend's 16px. What draws it rounds it as its own display needs.
public enum ThemeLength {
    /// The frontend's root font size, which `rem` and, for a theme variable, `em` count in.
    private static let rootFontSize = 16.0

    /// Reads one CSS length. `nil` for a percentage, a `calc()`, several values or anything else
    /// that is not a single length.
    public static func points(css: String) -> Double? {
        let value = css.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !value.isEmpty, !value.contains(where: \.isWhitespace) else {
            return nil
        }
        for (unit, scale) in [("rem", rootFontSize), ("em", rootFontSize), ("px", 1.0)] where value.hasSuffix(unit) {
            return number(value.dropLast(unit.count)).map { $0 * scale }
        }
        // Only zero may go without a unit.
        return number(Substring(value)).flatMap { $0 == 0 ? 0 : nil }
    }

    /// A CSS number: `12`, `-3.5`, `.5`. `Double` alone would also take `inf`, `nan` and `0x10`.
    private static func number(_ text: Substring) -> Double? {
        guard !text.isEmpty, text.allSatisfy({ $0.isNumber || $0 == "." || $0 == "-" || $0 == "+" }) else {
            return nil
        }
        return Double(text)
    }
}
