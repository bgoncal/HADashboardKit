@testable import HADashboardRuntimeKit
import Testing

/// The CSS lengths a theme writes for a radius or a border, read in points.
struct ThemeLengthTests {
    @Test(arguments: [
        ("18px", 18.0),
        ("0.5px", 0.5),
        (".5px", 0.5),
        ("0", 0.0),
        ("0px", 0.0),
        ("  34PX ", 34.0),
        ("-3.5px", -3.5),
        ("1rem", 16.0),
        ("0.75em", 12.0),
    ])
    func aLengthIsRead(css: String, points: Double) {
        #expect(ThemeLength.points(css: css) == points)
    }

    /// A number without a unit is only a length when it is zero, and a percentage, a `calc()`, a
    /// keyword or several lengths are for whoever reads the variable to fall back from.
    @Test(arguments: ["", "12", "50%", "calc(1px + 2px)", "12px 4px", "none", "px", "infpx", "0x10px", "var(--radius)"])
    func whatIsNotOneLengthIsNotRead(css: String) {
        #expect(ThemeLength.points(css: css) == nil)
    }
}
