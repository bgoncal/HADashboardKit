import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Themes resolve as the frontend applies them: which one, in which mode, and what every
/// variable then is.
struct ThemeEngineTests {
    private let themes = DashboardThemes(value: [
        "themes": [
            "Ocean": [
                "primary-color": "#0b5394",
                "card-background-color": "var(--ocean-card)",
                "ocean-card": "rgb(230, 240, 250)",
                "modes": [
                    "light": ["primary-background-color": "#eef5fb"],
                    "dark": ["primary-background-color": "#0a1a2a", "card-background-color": "#102030"],
                ],
            ],
            "Night": ["modes": ["dark": ["primary-color": "#bb86fc"]]],
            "Plain": ["primary-color": "red"],
        ],
        "default_theme": "default",
        "default_dark_theme": "Night",
    ])

    // MARK: - Colours

    @Test func cssColoursAreRead() {
        #expect(ThemeColor(css: "#09c") == ThemeColor(red: 0, green: 153, blue: 204))
        #expect(ThemeColor(css: "#0099cc80")?.alpha == 128.0 / 255)
        #expect(ThemeColor(css: "rgba(0, 0, 0, 0.12)") == ThemeColor(red: 0, green: 0, blue: 0, alpha: 0.12))
        #expect(ThemeColor(css: "rgb(10 20 30 / 50%)") == ThemeColor(red: 10, green: 20, blue: 30, alpha: 0.5))
        #expect(ThemeColor(css: "transparent")?.alpha == 0)
        #expect(ThemeColor(css: "Orange") == ThemeColor(red: 255, green: 165, blue: 0))
        #expect(ThemeColor(css: "var(--primary-color)") == nil)
        #expect(ThemeColor(red: 0, green: 154, blue: 199).hex == "#009ac7")
    }

    // MARK: - The frontend's own theme

    @Test func withoutAThemeEveryVariableIsTheFrontendsDefault() {
        let light = ThemeEngine.appTheme(themes: DashboardThemes(), settings: nil, prefersDark: false)
        #expect(light.name == "default")
        #expect(!light.isDark)
        #expect(light.color(of: "--primary-color")?.hex == "#009ac7")
        #expect(light.color(of: "card-background-color")?.hex == "#ffffff")
        // A colour made of another's channels.
        #expect(light.color(of: "chip-background-color")?.alpha == 0.15)
        #expect(light.value(of: "no-such-variable") == nil)

        let dark = ThemeEngine.appTheme(themes: DashboardThemes(), settings: nil, prefersDark: true)
        #expect(dark.isDark)
        #expect(dark.color(of: "card-background-color")?.hex == "#1c1c1c")
        #expect(dark.color(of: "primary-background-color")?.hex == "#111111")
    }

    /// Checked against the frontend's own code (its `convert-color`, `lab` and culori).
    @Test func colorsPickedForTheDefaultThemeAreDerivedAsTheFrontendDerivesThem() {
        let theme = ThemeEngine.appTheme(
            themes: DashboardThemes(),
            settings: ThemeSettings(primaryColor: "#ff5722", accentColor: "#3f51b5"),
            prefersDark: false
        )
        let expected = [
            "primary-color": "#ff5722", "light-primary-color": "#ff8a50", "dark-primary-color": "#c41c00",
            "darker-primary-color": "#8c0000", "text-primary-color": "#fff", "text-light-primary-color": "#212121",
            "state-icon-color": "#c41c00", "accent-color": "#3f51b5", "text-accent-color": "#fff",
            "ha-color-primary-5": "#200000", "ha-color-primary-10": "#390000", "ha-color-primary-20": "#690000",
            "ha-color-primary-30": "#9a0000", "ha-color-primary-40": "#cc2400", "ha-color-primary-50": "#ff5722",
            "ha-color-primary-60": "#ff7e56", "ha-color-primary-70": "#ffa07f", "ha-color-primary-80": "#ffc1a7",
            "ha-color-primary-90": "#ffe1ce", "ha-color-primary-95": "#fff1e1", "rgb-primary-color": "255, 87, 34",
        ]
        for (name, value) in expected {
            #expect(theme.rules[name] == value, "\(name)")
        }

        let dark = ThemeEngine.appTheme(
            themes: DashboardThemes(),
            settings: ThemeSettings(primaryColor: "#3f51b5"),
            prefersDark: true
        )
        #expect(dark.rules["app-header-background-color"] == "#15171f")
        #expect(dark.rules["light-primary-color"] == "#757de8")
        #expect(dark.rules["text-light-primary-color"] == "#fff")
        #expect(dark.rules["ha-color-primary-95"] == "#f3feff")
    }

    @Test func aServerInRecoveryModeIsDrawnInItsRed() {
        let theme = ThemeEngine.appTheme(
            themes: themes,
            settings: ThemeSettings(theme: "Ocean"),
            prefersDark: false,
            isRecoveryMode: true
        )
        #expect(theme.name == "default")
        #expect(theme.color(of: "primary-color")?.hex == "#db4437")
    }

    // MARK: - The server's themes

    @Test func aThemeSetsItsVariablesAndItsModesOnTopOfTheDefaults() {
        let light = ThemeEngine.appTheme(themes: themes, settings: ThemeSettings(theme: "Ocean"), prefersDark: false)
        #expect(light.color(of: "primary-color")?.hex == "#0b5394")
        #expect(light.value(of: "rgb-primary-color") == "11, 83, 148")
        #expect(light.color(of: "card-background-color") == ThemeColor(red: 230, green: 240, blue: 250))
        #expect(light.color(of: "primary-background-color")?.hex == "#eef5fb")
        // What the theme leaves alone is the default, which follows what it changed.
        #expect(light.color(of: "secondary-background-color")?.hex == "#e5e5e5")

        let dark = ThemeEngine.appTheme(themes: themes, settings: ThemeSettings(theme: "Ocean"), prefersDark: true)
        #expect(dark.color(of: "card-background-color")?.hex == "#102030")
        #expect(dark.color(of: "primary-background-color")?.hex == "#0a1a2a")
    }

    @Test func aThemesPrimaryColourGivesItsPalette() {
        let picked = ThemeEngine.appTheme(
            themes: DashboardThemes(),
            settings: ThemeSettings(primaryColor: "#ff9800"),
            prefersDark: false
        )
        let palette = [
            "light-primary-color", "dark-primary-color", "darker-primary-color",
            "ha-color-primary-5", "ha-color-primary-40", "ha-color-primary-95",
        ]
        let themes = DashboardThemes(themes: [
            "Sunset": .init(variables: ["primary-color": "#ff9800", "dark-primary-color": "#010203"]),
            "Header": .init(variables: ["primary-color": "#101010"]),
            "Steps": .init(variables: ["primary-color": "#ff9800", "ha-color-primary-40": "#010203"]),
        ])
        let sunset = ThemeEngine.resolve(themes: themes, themeName: "Sunset", isDark: false)
        for name in palette where name != "dark-primary-color" {
            #expect(sunset.rules[name] == picked.rules[name], "\(name)")
        }
        // What the theme says itself wins.
        #expect(sunset.rules["dark-primary-color"] == "#010203")
        // The colours on it are the theme's to say.
        #expect(sunset.rules["text-primary-color"] == nil)

        // A near black one, as older themes have for their header, is made lighter for the palette.
        let header = ThemeEngine.resolve(themes: themes, themeName: "Header", isDark: false)
        #expect(header.rules["primary-color"] == "#101010")
        let lighter = ThemeEngine.appTheme(
            themes: DashboardThemes(),
            settings: ThemeSettings(primaryColor: ThemeColor(red: 16, green: 16, blue: 16).normalizedLuminance.hex),
            prefersDark: false
        )
        #expect(header.rules["ha-color-primary-40"] == lighter.rules["ha-color-primary-40"])

        // A theme with steps of its own palette keeps to them.
        let steps = ThemeEngine.resolve(themes: themes, themeName: "Steps", isDark: false)
        #expect(steps.rules["ha-color-primary-40"] == "#010203")
        #expect(steps.rules["ha-color-primary-95"] == nil)
    }

    @Test func colorsPickedCountWhereTheThemeLeavesThemOpen() {
        let themes = DashboardThemes(themes: [
            "Open": .init(variables: ["card-background-color": "#eeeeee"]),
            "Primary": .init(variables: ["primary-color": "#0b5394"]),
            "Accent": .init(variables: ["accent-color": "#0b5394"]),
        ])
        func rules(_ theme: String) -> [String: String] {
            ThemeEngine.appTheme(
                themes: themes,
                settings: ThemeSettings(theme: theme, primaryColor: "#ff5722", accentColor: "#3f51b5"),
                prefersDark: false
            ).rules
        }
        #expect(rules("Open")["primary-color"] == "#ff5722")
        #expect(rules("Open")["accent-color"] == "#3f51b5")
        #expect(rules("Open")["card-background-color"] == "#eeeeee")
        #expect(rules("Primary")["primary-color"] == "#0b5394")
        #expect(rules("Primary")["accent-color"] == "#3f51b5")
        #expect(rules("Accent")["primary-color"] == "#ff5722")
        #expect(rules("Accent")["accent-color"] == "#0b5394")
        #expect(rules("Accent")["text-accent-color"] == nil)
        // A theme the server does not have takes no colours.
        #expect(rules("Gone")["primary-color"] == nil)
    }

    @Test func whichThemeAndModeFollowTheUserTheServerAndTheTheme() {
        // Nothing chosen: the server's default, and its dark default in dark mode.
        #expect(ThemeEngine.appTheme(themes: themes, settings: nil, prefersDark: false).name == "default")
        let night = ThemeEngine.appTheme(themes: themes, settings: nil, prefersDark: true)
        #expect(night.name == "Night")
        #expect(night.color(of: "primary-color")?.hex == "#bb86fc")
        // The user's choice of mode wins over the device's.
        #expect(ThemeEngine.appTheme(themes: themes, settings: ThemeSettings(dark: true), prefersDark: false).isDark)
        // A theme with no dark mode is light; one with only a dark mode is dark.
        #expect(
            !ThemeEngine.appTheme(themes: themes, settings: ThemeSettings(theme: "Plain"), prefersDark: true)
                .isDark
        )
        #expect(
            ThemeEngine.appTheme(themes: themes, settings: ThemeSettings(theme: "Night"), prefersDark: false)
                .isDark
        )
        // A theme the server does not have leaves the defaults.
        let missing = ThemeEngine.appTheme(themes: themes, settings: ThemeSettings(theme: "Gone"), prefersDark: false)
        #expect(missing.color(of: "primary-color")?.hex == "#009ac7")
    }

    @Test func whatTheUserSavedIsRead() {
        #expect(
            ThemeSettings(value: ["theme": "Ocean", "dark": false, "primaryColor": "#123456"])
                == ThemeSettings(theme: "Ocean", dark: false, primaryColor: "#123456")
        )
        #expect(ThemeSettings(value: ["theme": ""]) == ThemeSettings())
        #expect(ThemeSettings(value: nil) == ThemeSettings())
    }

    // MARK: - Resolution

    @Test func referencesAreFollowedWithTheirFallbacksAndLoopsEndNowhere() {
        let theme = ResolvedTheme(name: "x", isDark: false, rules: [
            "a": "var(--b)",
            "b": "var(--missing, var(--c, #ff0000))",
            "c": "rgba(var(--rgb-primary-color), 0.5)",
            "loop": "var(--loop-two)",
            "loop-two": "var(--loop)",
        ])
        #expect(theme.value(of: "a") == "rgba(0, 154, 199, 0.5)")
        #expect(theme.color(of: "--a") == ThemeColor(red: 0, green: 154, blue: 199, alpha: 0.5))
        #expect(theme.value(of: "loop") == nil)
        #expect(theme.color(css: "var(--missing, red)") == ThemeColor(red: 255, green: 0, blue: 0))
    }
}
