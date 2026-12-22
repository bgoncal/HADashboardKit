@testable import HADashboardRuntimeKit
import Testing

/// A theme's `box-shadow`, read as the browser reads it.
struct ThemeShadowTests {
    private static let black20 = ThemeColor(red: 0, green: 0, blue: 0, alpha: 0.2)

    @Test func noneIsNoShadowAtAll() {
        #expect(ThemeShadow.list(css: "none") == [])
        #expect(ThemeShadow.list(css: " None ") == [])
    }

    @Test func aShadowIsItsOffsetsBlurSpreadAndColour() {
        #expect(ThemeShadow.list(css: "0px 2px 4px 1px rgba(0, 0, 0, 0.2)") == [
            ThemeShadow(x: 0, y: 2, blur: 4, spread: 1, color: Self.black20),
        ])
        #expect(ThemeShadow.list(css: "1px 2px #000") == [
            ThemeShadow(x: 1, y: 2, color: ThemeColor(red: 0, green: 0, blue: 0)),
        ])
    }

    /// The colour and `inset` may come before or after the lengths.
    @Test func theColourAndInsetMayComeFirst() {
        let expected = [ThemeShadow(x: 0, y: 1, blur: 3, color: Self.black20, isInset: true)]

        #expect(ThemeShadow.list(css: "inset rgba(0,0,0,0.2) 0 1px 3px") == expected)
        #expect(ThemeShadow.list(css: "0 1px 3px rgba(0,0,0,0.2) inset") == expected)
    }

    /// Frosted Glass's card: two inset highlights and a soft drop shadow, split at the commas
    /// between shadows and not at the ones inside a colour.
    @Test func severalShadowsAreReadInOrder() {
        let css = "3px 3px 0.5px -3.5px rgba(255, 255, 255, 0.30) inset, "
            + "-2px -2px 0.5px -2px rgba(255, 255, 255, 0.30) inset, 0px 4px 12px rgba(0, 0, 0, 0.2)"
        let white30 = ThemeColor(red: 255, green: 255, blue: 255, alpha: 0.3)

        #expect(ThemeShadow.list(css: css) == [
            ThemeShadow(x: 3, y: 3, blur: 0.5, spread: -3.5, color: white30, isInset: true),
            ThemeShadow(x: -2, y: -2, blur: 0.5, spread: -2, color: white30, isInset: true),
            ThemeShadow(x: 0, y: 4, blur: 12, color: Self.black20),
        ])
    }

    /// One shadow that cannot be read leaves the whole value unread, so that a card keeps its own
    /// shadow rather than part of the theme's.
    @Test(arguments: [
        "",
        "2px rgba(0,0,0,0.2)",
        "1px 2px 3px 4px 5px #000",
        "1px 2px",
        "1px 2px -3px #000",
        "1px 2px #000 #fff",
        "inset inset 1px 2px #000",
        "1px 2px #000, wide",
        "1px 2px hsl(0, 0%, 0%)",
    ])
    func whatIsNotABoxShadowIsNotRead(css: String) {
        #expect(ThemeShadow.list(css: css) == nil)
    }

    @Test func aThemeAnswersForItsLengthsAndShadows() {
        let theme = ResolvedTheme(name: "glass", isDark: false, rules: [
            "radius": "18px",
            "ha-card-border-radius": "var(--radius)",
            "ha-card-border-width": "var(--missing, 0.5px)",
            "depth": "0 4px 12px rgba(0, 0, 0, 0.2)",
            "ha-card-box-shadow": "var(--depth)",
            "ha-card-background": "linear-gradient(red, blue)",
        ])

        #expect(theme.length(of: "ha-card-border-radius") == 18)
        #expect(theme.length(of: "--ha-card-border-width") == 0.5)
        #expect(theme.length(of: "ha-card-background") == nil)
        #expect(theme.length(of: "not-set") == nil)
        #expect(theme.shadows(of: "ha-card-box-shadow") == [ThemeShadow(x: 0, y: 4, blur: 12, color: Self.black20)])
        #expect(theme.shadows(of: "ha-card-border-radius") == nil)
        #expect(theme.shadows(of: "not-set") == nil)
    }
}
