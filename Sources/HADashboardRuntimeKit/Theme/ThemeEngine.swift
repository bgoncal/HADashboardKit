import Foundation

/// Which theme applies and what it sets: the frontend's `themes-mixin` (`_applyTheme`) and
/// `applyThemesOnElement`, without an element.
public enum ThemeEngine {
    /// The theme the whole app is drawn in.
    ///
    /// - Parameters:
    ///   - settings: what the user chose in their profile; `nil` when they never chose.
    ///   - prefersDark: whether the device is in dark mode, which "automatic" follows.
    ///   - isRecoveryMode: a server in recovery mode is drawn in its own red, whatever was chosen.
    public static func appTheme(
        themes: DashboardThemes,
        settings: ThemeSettings?,
        prefersDark: Bool,
        isRecoveryMode: Bool = false
    ) -> ResolvedTheme {
        var settings = settings ?? ThemeSettings()
        if isRecoveryMode {
            settings.theme = DashboardThemes.defaultName
            settings.primaryColor = "#db4437"
            settings.accentColor = "#ffca28"
        }
        var isDark = settings.dark ?? prefersDark
        let name = settings.theme
            ?? (isDark ? themes.defaultDarkTheme : nil)
            ?? themes.defaultTheme
        if let theme = themes.themes[name] {
            isDark = theme.isDark(preferringDark: isDark)
        }
        return resolve(themes: themes, themeName: name, settings: settings, isDark: isDark)
    }

    /// A theme as it applies where it is set: the whole app, or a view or card whose `theme:`
    /// names one, in the app's mode.
    public static func resolve(
        themes: DashboardThemes,
        themeName: String,
        settings: ThemeSettings? = nil,
        isDark: Bool
    ) -> ResolvedTheme {
        let isDefault = themeName == DashboardThemes.defaultName
        let theme = isDefault ? nil : themes.themes[themeName]?.variables(isDark: isDark)
        var rules: [String: String] = isDark ? FrontendThemeDefaults.dark : [:]
        // The colours a user picked count wherever the theme leaves them open.
        if isDefault || theme != nil {
            rules.merge(userColorRules(
                primary: theme?.setsPrimaryColor == true ? nil : settings?.primaryColor,
                accent: theme?.setsAccentColor == true ? nil : settings?.accentColor,
                tintsHeader: isDefault && isDark
            )) { _, new in new }
        }
        if let theme {
            // A theme that sets the primary colour alone gets the palette that goes with it. Older
            // themes often use a near black one for the header, which is made lighter for it.
            if !theme.setsPrimaryPalette, let primary = theme["primary-color"].flatMap(ThemeColor.init(css:)) {
                rules.merge(primaryPaletteRules(of: primary.normalizedLuminance)) { _, new in new }
            }
            rules.merge(theme) { _, new in new }
        }
        return ResolvedTheme(name: themeName, isDark: isDark, rules: withRGBVariables(rules))
    }

    /// `getUserColorRules`: what the colours a user picked set.
    private static func userColorRules(primary: String?, accent: String?, tintsHeader: Bool) -> [String: String] {
        var rules: [String: String] = [:]
        if let primary, let color = ThemeColor(css: primary) {
            if tintsHeader {
                rules["app-header-background-color"] = blend(color, ThemeColor(red: 0x12, green: 0x12, blue: 0x12), 8)
                    .hex
            }
            let lightPrimary = ThemeColorMath.color(ThemeColorMath.brighten(ThemeColorMath.lab(color)))
            rules.merge(primaryPaletteRules(of: color)) { _, new in new }
            rules["primary-color"] = primary
            rules["text-primary-color"] = textColor(on: color)
            rules["text-light-primary-color"] = textColor(on: lightPrimary)
            rules["state-icon-color"] = rules["dark-primary-color"]
        }
        if let accent, let color = ThemeColor(css: accent) {
            rules["accent-color"] = accent
            rules["text-accent-color"] = textColor(on: color)
        }
        return rules
    }

    /// `getPrimaryPaletteRules`: the shades made from a primary colour.
    private static func primaryPaletteRules(of primary: ThemeColor) -> [String: String] {
        let lab = ThemeColorMath.lab(primary)
        var rules = ThemeColorMath.palette(of: primary, label: "primary")
        rules["light-primary-color"] = ThemeColorMath.color(ThemeColorMath.brighten(lab)).hex
        rules["dark-primary-color"] = ThemeColorMath.color(ThemeColorMath.darken(lab)).hex
        rules["darker-primary-color"] = ThemeColorMath.color(ThemeColorMath.darken(lab, by: 2)).hex
        return rules
    }

    /// White on a colour too dark for the frontend's dark text, its dark text otherwise.
    private static func textColor(on color: ThemeColor) -> String {
        ThemeColorMath.contrast(color, ThemeColor(red: 33, green: 33, blue: 33)) < 6 ? "#fff" : "#212121"
    }

    /// `hexBlend`: `blend` percent of the first colour over the second.
    private static func blend(_ first: ThemeColor, _ second: ThemeColor, _ blend: Double) -> ThemeColor {
        func mix(_ one: Double, _ two: Double) -> Double {
            (two + (one - two) * (blend / 100)).rounded(.down)
        }
        return ThemeColor(
            red: mix(first.red, second.red),
            green: mix(first.green, second.green),
            blue: mix(first.blue, second.blue)
        )
    }

    /// `processTheme`: each hex colour the theme sets gets its `rgb-` twin, unless the theme
    /// sets that too.
    private static func withRGBVariables(_ rules: [String: String]) -> [String: String] {
        var result = rules
        for (name, value) in rules where value.hasPrefix("#") && rules["rgb-\(name)"] == nil {
            if let color = ThemeColor(css: value) {
                result["rgb-\(name)"] = color.rgbTriplet
            }
        }
        return result
    }
}
