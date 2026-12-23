import Foundation

/// What a theme's font variables say, read from CSS. Which of the families there is on the device
/// is for whoever draws the text.
public enum ThemeFont {
    /// The families of a `font-family`, in order and without their quotes. `nil` when it names none.
    public static func families(css: String) -> [String]? {
        let families = ThemeCSSList.split(css, at: ",").compactMap { name -> String? in
            let quotes = CharacterSet(charactersIn: "\"'")
            let family = name.trimmingCharacters(in: quotes).trimmingCharacters(in: .whitespacesAndNewlines)
            return family.isEmpty || family.contains("(") ? nil : family
        }
        return families.isEmpty ? nil : families
    }

    /// A `font-weight` as its number, 1 to 1000. `nil` for one relative to the text around it.
    public static func weight(css: String) -> Double? {
        let value = css.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let weight = ThemeFontWeightKeyword(rawValue: value)?.weight ?? ThemeLength.unitless(css: value)
        return weight.flatMap { (1 ... 1000).contains($0) ? $0 : nil }
    }
}
