@testable import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

/// What goes behind a view, in the order the frontend's `hui-view-background` goes by, and what
/// the page looks like without a background it was meant to have.
struct ThemePageTests {
    private static func theme(_ rules: [String: String], isDark: Bool = false) -> ResolvedTheme {
        let themes = DashboardThemes(themes: ["test": .init(variables: rules, light: [:], dark: isDark ? [:] : nil)])
        return ThemeEngine.resolve(themes: themes, themeName: "test", isDark: isDark)
    }

    private static func config(_ value: HADashboardValue) throws -> HADashboardBackground {
        try #require(HADashboardBackground(value: value))
    }

    /// How far a card is from the page, in lightness.
    private static func difference(of card: ThemeColor, from page: ThemeColor) -> Double {
        abs(ThemeColorMath.lab(card.composited(over: page)).l - ThemeColorMath.lab(page).l)
    }

    // MARK: - Whose background

    /// The default theme has none: the page is the colour it always was, and stays it.
    @Test(arguments: [false, true])
    func theFrontendsOwnThemeIsThePlainPage(isDark: Bool) {
        let theme: ResolvedTheme = isDark ? .dark : .light
        let page = ThemePage(theme: theme)

        #expect(page.color == theme.color(of: "primary-background-color"))
        #expect(page.fallbackColor == page.color)
        #expect(page.layers.isEmpty)
        #expect(!page.isUnreadable)
    }

    @Test func whatIsFixedStaysWhereItIs() throws {
        let fixed = Self.theme(["lovelace-background": "url(/a.png) fixed"])

        #expect(ThemePage(theme: fixed).isFixed)
        #expect(!ThemePage(theme: Self.theme(["lovelace-background": "url(/a.png)"])).isFixed)
        #expect(!ThemePage(theme: .light).isFixed)
        // The view's own is the one that counts.
        #expect(!ThemePage(theme: fixed, background: try Self.config(["image": "/b.png"])).isFixed)
    }

    @Test func theThemesIsBehindAViewWithoutOne() {
        #expect(ThemePage(theme: Self.theme(["lovelace-background": "url(/a.png)"])).pictures == ["/a.png"])
        #expect(ThemePage(theme: Self.theme(["ha-panel-background": "url(/b.png)"])).pictures == ["/b.png"])
        #expect(ThemePage(theme: Self.theme([
            "lovelace-background": "url(/a.png)", "ha-panel-background": "url(/b.png)",
        ])).pictures == ["/a.png"])
    }

    @Test func theViewsGoesBeforeTheThemes() throws {
        let theme = Self.theme(["lovelace-background": "url(/a.png)"])

        #expect(ThemePage(theme: theme, background: try Self.config(["image": "/v.png"])).pictures == ["/v.png"])
        #expect(ThemePage(theme: theme, background: try Self.config("url(/v.png)")).pictures == ["/v.png"])
        // One that only says how a picture would be laid out has nothing to put there.
        #expect(ThemePage(theme: theme, background: try Self.config(["opacity": 50])).pictures == ["/a.png"])
    }

    /// `lovelace-background: var(--primary-background-color)`, as Metro and LCARS write it.
    @Test func aColourIsThePages() {
        let theme = Self.theme([
            "primary-background-color": "#102030", "lovelace-background": "var(--primary-background-color)",
        ])

        #expect(ThemePage(theme: theme).color == ThemeColor(red: 16, green: 32, blue: 48))
        #expect(ThemePage(theme: theme).layers.isEmpty)
    }

    @Test func aSeeThroughColourLiesOverThePage() throws {
        let page = ThemePage(
            theme: Self.theme(["primary-background-color": "#ffffff"]),
            background: try Self.config("rgba(0, 0, 0, 0.5)")
        )

        #expect(page.color == ThemeColor(red: 127.5, green: 127.5, blue: 127.5))
    }

    // MARK: - Without it

    /// iOS Themes in light mode: white cards of which four parts in ten show, on a page that is
    /// nearly white. Over the picture they stand out; over the page alone they would be gone.
    @Test func seeThroughCardsStandOutFromThePageWithoutItsPicture() throws {
        let card = "rgba(255, 255, 255, 0.4)"
        let page = ThemePage(theme: Self.theme([
            "primary-background-color": "#f2f2f7",
            "ha-card-background": card,
            "lovelace-background": "center / cover no-repeat url('/local/missing.jpg')",
        ]))
        let drawn = try #require(ThemeColor(css: card))

        #expect(Self.difference(of: drawn, from: page.color) < ResolvedTheme.minimumDifference)
        #expect(Self.difference(of: drawn, from: page.fallbackColor) >= ResolvedTheme.minimumDifference)
        // The page is what moves, and away from the card.
        #expect(ThemeColorMath.lab(page.fallbackColor).l < ThemeColorMath.lab(page.color).l)
    }

    /// The same in dark mode, where a dark card over black is the one that would be gone.
    @Test func soDoSeeThroughDarkCards() throws {
        let card = "rgba(28, 28, 30, 0.5)"
        let page = ThemePage(theme: Self.theme([
            "primary-background-color": "#1c1c1e",
            "ha-card-background": card,
            "lovelace-background": "url('/local/missing.jpg')",
        ], isDark: true))
        let drawn = try #require(ThemeColor(css: card))

        #expect(Self.difference(of: drawn, from: page.fallbackColor) >= ResolvedTheme.minimumDifference)
    }

    /// Frosted Glass: nothing of the card but its border.
    @Test func aCardWithOnlyABorderIsToldByTheBorder() throws {
        let border = "rgba(255, 255, 255, 0.3)"
        let page = ThemePage(theme: Self.theme([
            "primary-background-color": "#fafafa",
            "ha-card-background": "transparent",
            "ha-card-border-color": border,
            "lovelace-background": "url('/local/missing.jpg')",
        ]))
        let drawn = try #require(ThemeColor(css: border))

        #expect(Self.difference(of: drawn, from: page.fallbackColor) >= ResolvedTheme.minimumDifference)
    }

    @Test func thePageStaysForCardsNothingShowsThrough() {
        let page = ThemePage(theme: Self.theme([
            "primary-background-color": "#ffffff", "card-background-color": "#ffffff",
            "lovelace-background": "url('/local/missing.jpg')",
        ]))

        #expect(page.fallbackColor == page.color)
    }

    @Test func aBackgroundThatCannotBeReadIsSaidToBe() throws {
        #expect(ThemePage(theme: Self.theme(["lovelace-background": "conic-gradient(red, blue)"])).isUnreadable)
        #expect(ThemePage(theme: .light, background: try Self.config("conic-gradient(red, blue)")).isUnreadable)
        #expect(!ThemePage(theme: Self.theme(["lovelace-background": "none"])).isUnreadable)
    }
}
