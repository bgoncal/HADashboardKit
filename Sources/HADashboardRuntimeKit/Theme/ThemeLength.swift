import Foundation

/// A length a theme variable resolves to, in points: `18px`, `0.5px`, `0`, `1.5rem` or `1em` at the
/// frontend's 14px, and a `calc()` of those. What draws it rounds it as its own display needs.
public enum ThemeLength {
    /// The frontend's root font size (`html` in its `typography.globals.ts`), which `rem` and, for a
    /// theme variable, `em` count in.
    private static let rootFontSize = 14.0

    /// Reads one CSS length. `nil` for a percentage, several values or anything else that is not a
    /// single length.
    public static func points(css: String) -> Double? {
        let value = css.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let calc = ThemeCalc.value(css: value) {
            return calc.isLength ? calc.amount : nil
        }
        // Only zero may go without a unit.
        return single(value) ?? number(value).flatMap { $0 == 0 ? 0 : nil }
    }

    /// Reads one CSS number without a unit, or a `calc()` that comes to one.
    public static func unitless(css: String) -> Double? {
        let value = css.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let calc = ThemeCalc.value(css: value) {
            return calc.isLength ? nil : calc.amount
        }
        return number(value)
    }

    /// A number with a unit, in lower case and nothing around it.
    static func single(_ value: String) -> Double? {
        for (unit, scale) in [("rem", rootFontSize), ("em", rootFontSize), ("px", 1.0)] where value.hasSuffix(unit) {
            return number(value.dropLast(unit.count)).map { $0 * scale }
        }
        return nil
    }

    /// A CSS number: `12`, `-3.5`, `.5`. `Double` alone would also take `inf`, `nan` and `0x10`.
    static func number(_ text: some StringProtocol) -> Double? {
        guard !text.isEmpty, text.allSatisfy({ $0.isNumber || $0 == "." || $0 == "-" || $0 == "+" }) else {
            return nil
        }
        return Double(text)
    }
}
