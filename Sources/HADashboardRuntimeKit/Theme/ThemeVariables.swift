import Foundation

/// What a theme's variables, by name without the leading `--`, decide of the colours a user can
/// otherwise pick (`themeDefinesColor` of the frontend).
extension [String: String] {
    /// Whether they set the primary colour: setting any step of its palette counts.
    var setsPrimaryColor: Bool {
        self["primary-color"] != nil || setsPrimaryPalette
    }

    var setsPrimaryPalette: Bool {
        keys.contains { $0.hasPrefix("ha-color-primary-") }
    }

    var setsAccentColor: Bool {
        self["accent-color"] != nil
    }
}
