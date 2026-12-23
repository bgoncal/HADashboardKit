@testable import HADashboardRuntimeKit
import Testing

/// A CSS gradient, read with every colour's place worked out.
struct ThemeGradientTests {
    private static let black = ThemeColor(red: 0, green: 0, blue: 0)
    private static let white = ThemeColor(red: 255, green: 255, blue: 255)

    @Test(arguments: [
        ("linear-gradient(#000, #fff)", ThemeGradientDirection.angle(180)),
        ("linear-gradient(45deg, #000, #fff)", .angle(45)),
        ("linear-gradient(0.25turn, #000, #fff)", .angle(90)),
        ("linear-gradient(100grad, #000, #fff)", .angle(90)),
        ("linear-gradient(to right, #000, #fff)", .angle(90)),
        ("linear-gradient(to top, #000, #fff)", .angle(0)),
        ("linear-gradient(to bottom left, #000, #fff)", .corner(ThemeBackgroundPosition(x: 0, y: 1))),
        ("radial-gradient(#000, #fff)", .ellipse(center: .center)),
        ("radial-gradient(circle at top left, #000, #fff)", .circle(center: ThemeBackgroundPosition(x: 0, y: 0))),
        ("radial-gradient(ellipse at 20% 80%, #000, #fff)", .ellipse(center: ThemeBackgroundPosition(x: 0.2, y: 0.8))),
    ])
    func itRunsTheWayItSays(css: String, direction: ThemeGradientDirection) {
        #expect(ThemeGradient(css: css) == ThemeGradient(direction: direction, stops: [
            ThemeGradientStop(color: Self.black, location: 0),
            ThemeGradientStop(color: Self.white, location: 1),
        ]))
    }

    /// The ends go to the ends, the ones between are spread, and none comes before the last.
    @Test func coloursWithoutAPlaceAreGivenOne() {
        #expect(
            ThemeGradient(css: "linear-gradient(red, rgba(0, 0, 0, 0.5), blue, lime 75%, white)")?.stops
                .map(\.location) == [0, 0.25, 0.5, 0.75, 1]
        )
        #expect(ThemeGradient(css: "linear-gradient(red 50%, blue 20%, lime)")?.stops.map(\.location) == [0.5, 0.5, 1])
    }

    @Test(arguments: [
        "linear-gradient(#000)",
        "linear-gradient(45deg, #000)",
        "linear-gradient(sideways, #000, #fff)",
        "linear-gradient(#000 20px, #fff)",
        "linear-gradient(#000, not-a-colour)",
        "radial-gradient(circle 20px at center, #000, #fff)",
        "conic-gradient(#000, #fff)",
        "repeating-linear-gradient(#000, #fff)",
        "url(/local/a.png)",
        "",
    ])
    func whatCannotBeReadIsNoGradient(css: String) {
        #expect(ThemeGradient(css: css) == nil)
    }
}
