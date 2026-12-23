@testable import HADashboardRuntimeKit
import Testing

/// The families and weights a theme's font variables say.
struct ThemeFontTests {
    @Test func familiesKeepTheirOrderAndLoseTheirQuotes() {
        #expect(ThemeFont.families(css: "Tungsten, 'Antonio', \"Segoe UI\" , -apple-system,sans-serif")
            == ["Tungsten", "Antonio", "Segoe UI", "-apple-system", "sans-serif"])
        #expect(ThemeFont.families(css: "'Name, with a comma'") == ["Name, with a comma"])
    }

    @Test(arguments: ["", " , ", "''", "var(--font)"])
    func whatNamesNoFamilyIsNotRead(css: String) {
        #expect(ThemeFont.families(css: css) == nil)
    }

    @Test(arguments: [("400", 400.0), (" Bold ", 700.0), ("normal", 400.0), ("350", 350.0), ("calc(300 + 100)", 400.0)])
    func aWeightIsRead(css: String, weight: Double) {
        #expect(ThemeFont.weight(css: css) == weight)
    }

    @Test(arguments: ["", "0", "1001", "bolder", "lighter", "inherit", "400px"])
    func whatIsNoWeightIsNotRead(css: String) {
        #expect(ThemeFont.weight(css: css) == nil)
    }

    @Test(arguments: ThemeFontWeightKeyword.allCases)
    func everyKeywordIsAWeight(keyword: ThemeFontWeightKeyword) {
        #expect(ThemeFont.weight(css: keyword.rawValue) == keyword.weight)
    }

    /// What a theme reaches when it counts in the frontend's type scale.
    @Test func theFrontendsTypeScaleIsDeclared() {
        #expect(ResolvedTheme.light.length(of: "--ha-font-size-l") == 16)
        #expect(ResolvedTheme.light.number(of: "--ha-font-size-scale") == 1)
        #expect(ResolvedTheme.dark.length(of: "--ha-font-size-2xl") == 24)
    }
}
