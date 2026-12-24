@testable import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

/// A CSS `background`, and what a dashboard is configured with, read into layers.
struct ThemeBackgroundTests {
    private static func picture(
        _ address: String,
        size: ThemeBackgroundSize = .cover,
        position: ThemeBackgroundPosition = .center,
        repeats: Bool = false
    ) -> ThemeBackgroundLayer {
        ThemeBackgroundLayer(content: .picture(address), size: size, position: position, repeats: repeats)
    }

    // MARK: - CSS

    /// iOS Themes' and Frosted Glass's.
    @Test(arguments: [
        "center / cover no-repeat fixed url('/local/wall.jpg')",
        "center / cover no-repeat url(\"/local/wall.jpg\") fixed",
        "url(/local/wall.jpg) no-repeat fixed center/cover",
        "fixed no-repeat url('/local/wall.jpg') 50% 50% / cover",
    ])
    func aPictureThatCoversThePage(css: String) {
        #expect(ThemeBackground(css: css) == ThemeBackground(
            layers: [Self.picture("/local/wall.jpg")],
            isFixed: true
        ))
    }

    /// Without a word about it a picture is its own size, in the corner, over and over.
    @Test func aPictureAloneIsLaidOutAsTheBrowserDoes() {
        #expect(ThemeBackground(css: "url(/a.png)") == ThemeBackground(layers: [
            Self.picture("/a.png", size: .auto, position: ThemeBackgroundPosition(x: 0, y: 0), repeats: true),
        ]))
    }

    @Test(arguments: [
        ("50% 0%", 0.5, 0.0),
        ("top", 0.5, 0.0),
        ("left 20%", 0.0, 0.2),
        ("bottom right", 1.0, 1.0),
        ("25%", 0.25, 0.5),
    ])
    func itsPlace(css: String, x: Double, y: Double) {
        #expect(
            ThemeBackground(css: "url(/a.png) \(css) no-repeat")?.layers.first?.position
                == ThemeBackgroundPosition(x: x, y: y)
        )
    }

    /// Unless it says it is fixed, it scrolls with the page.
    @Test(arguments: [
        ("url(/a.png)", false),
        ("url(/a.png) scroll", false),
        ("url(/a.png) local", false),
        ("url(/a.png) fixed", true),
        ("url(/a.png), fixed url(/b.png)", true),
        ("fixed linear-gradient(red, blue), url(/b.png)", true),
    ])
    func whetherItScrolls(css: String, isFixed: Bool) {
        #expect(ThemeBackground(css: css)?.isFixed == isFixed)
    }

    @Test func aColour() {
        #expect(ThemeBackground(css: "#ff0000") == ThemeBackground(color: ThemeColor(red: 255, green: 0, blue: 0)))
        #expect(ThemeBackground(css: "none") == ThemeBackground())
    }

    @Test func layersOverAColour() {
        let background = ThemeBackground(
            css: "linear-gradient(rgba(0, 0, 0, 0.5), transparent), url('/a.png') center / contain no-repeat #fff"
        )

        #expect(background?.color == ThemeColor(red: 255, green: 255, blue: 255))
        #expect(background?.layers.count == 2)
        #expect(background?.layers.last == Self.picture("/a.png", size: .contain))
    }

    @Test(arguments: [
        "",
        "url()",
        "url('/a.png)",
        "url(/a.png) 20px 10px",
        "url(/a.png) cover",
        "url(/a.png) center / 20px",
        "#fff, url(/a.png)",
        "something else",
        "var(--missing)",
    ])
    func whatCannotBeReadIsNoBackground(css: String) {
        #expect(ThemeBackground(css: css) == nil)
    }

    // MARK: - Configuration

    private static func config(_ value: HADashboardValue) throws -> HADashboardBackground {
        try #require(HADashboardBackground(value: value))
    }

    @Test func aConfiguredPictureCoversThePageUnlessItSaysOtherwise() throws {
        let plain = try Self.config(["image": "/local/a.png"])
        let laidOut = try Self.config([
            "image": "/local/a.png", "opacity": 40, "size": "auto", "alignment": "top left", "repeat": "repeat",
        ])

        #expect(
            ThemeBackground(config: plain, theme: .light) == ThemeBackground(layers: [Self.picture("/local/a.png")])
        )
        #expect(ThemeBackground(config: laidOut, theme: .light) == ThemeBackground(
            layers: [Self.picture(
                "/local/a.png", size: .auto, position: ThemeBackgroundPosition(x: 0, y: 0), repeats: true
            )],
            opacity: 0.4
        ))
    }

    @Test(arguments: [("fixed", true), ("scroll", false), ("sticky", false)])
    func aConfiguredPictureIsFixedOnlyWhenItSaysSo(attachment: String, isFixed: Bool) throws {
        let config = try Self.config(["image": "/local/a.png", "attachment": .string(attachment)])
        let plain = try Self.config(["image": "/local/a.png"])

        #expect(ThemeBackground(config: config, theme: .light)?.isFixed == isFixed)
        #expect(ThemeBackground(config: plain, theme: .light)?.isFixed == false)
    }

    /// The frontend leaves a zero out: a picture set to nothing is drawn in full.
    @Test func anOpacityOfZeroIsNone() throws {
        let config = try Self.config(["image": "/local/a.png", "opacity": 0])

        #expect(ThemeBackground(config: config, theme: .light)?.opacity == 1)
    }

    @Test func aPictureFromTheMediaBrowserKeepsItsId() throws {
        let config = try Self.config(["image": ["media_content_id": "media-source://image_upload/1"]])

        #expect(ThemeBackground(config: config, theme: .light)?.layers == [
            Self.picture("media-source://image_upload/1"),
        ])
    }

    /// A view's own CSS can lean on the theme's variables.
    @Test func variablesInItAreTheThemes() throws {
        let theme = ResolvedTheme(name: "test", isDark: false, rules: ["wall": "url(/a.png) center / cover no-repeat"])

        #expect(
            ThemeBackground(config: try Self.config("var(--wall)"), theme: theme)
                == ThemeBackground(layers: [Self.picture("/a.png")])
        )
        #expect(ThemeBackground(config: try Self.config("var(--nothing)"), theme: theme) == nil)
    }
}
