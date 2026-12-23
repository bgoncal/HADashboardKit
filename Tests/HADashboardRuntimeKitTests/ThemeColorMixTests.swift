@testable import HADashboardRuntimeKit
import Testing

/// CSS's `color-mix()`, against what Chromium draws for the same value.
struct ThemeColorMixTests {
    @Test(arguments: [
        ("color-mix(in oklch, #9944cc 80%, white)", [173, 110, 216, 255]),
        ("color-mix(in oklch, #9944cc 44%, black)", [46, 15, 64, 255]),
        ("color-mix(in oklch, #ff9900 80%, #3366cc)", [255, 118, 93, 255]),
        ("color-mix(in oklch, #ff0066, #3366ff)", [187, 59, 222, 255]),
        ("color-mix(in oklch shorter hue, red 25%, 75% blue)", [122, 0, 244, 255]),
        ("color-mix(in oklch, #ff9900 80%, transparent)", [255, 153, 0, 204]),
        ("color-mix(in oklab, #ff9900, #3366cc)", [157, 138, 146, 255]),
        ("color-mix(in srgb, #ff0000, black 30%)", [178, 0, 0, 255]),
        ("color-mix(in srgb, #ff0000, transparent 66%)", [255, 0, 0, 87]),
        ("color-mix(in srgb, rgba(255, 0, 0, 0.5) 40%, #0000ff)", [64, 0, 191, 204]),
        ("color-mix(in srgb, red 20%, blue 20%)", [128, 0, 128, 102]),
    ])
    func itIsWhatTheBrowserDraws(css: String, channels: [Double]) throws {
        let color = try #require(ThemeColor(css: css))

        for (own, expected) in zip([color.red, color.green, color.blue, color.alpha * 255], channels) {
            #expect(abs(own - expected) <= 1, "\(css): \(color)")
        }
    }

    /// LCARS' shades are mixes of its own colours, one inside the other.
    @Test func oneCanBeInsideAnother() {
        #expect(ThemeColor(css: "color-mix(in srgb, color-mix(in srgb, white, black), black)")?.hex == "#404040")
    }

    @Test(arguments: [
        "color-mix(in srgb, red 0%, blue 0%)",
        "color-mix(in srgb, red)",
        "color-mix(red, blue)",
        "color-mix(in hsl, red, blue)",
        "color-mix(in oklch longer hue, red, blue)",
        "color-mix(in srgb, red 120%, blue)",
        "color-mix(in srgb, var(--missing), blue)",
    ])
    func whatCannotBeReadIsNoColour(css: String) {
        #expect(ThemeColor(css: css) == nil)
    }
}
