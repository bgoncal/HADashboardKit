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
        ("1.5rem", 21.0),
        ("0.5em", 7.0),
        ("calc(1px + 2px)", 3.0),
        ("calc(16px * 1.25)", 20.0),
    ])
    func aLengthIsRead(css: String, points: Double) {
        #expect(ThemeLength.points(css: css) == points)
    }

    /// A number without a unit is only a length when it is zero, and a percentage, a
    /// keyword or several lengths are for whoever reads the variable to fall back from.
    @Test(arguments: ["", "12", "50%", "calc(2 * 3)", "12px 4px", "none", "px", "infpx", "0x10px", "var(--radius)"])
    func whatIsNotOneLengthIsNotRead(css: String) {
        #expect(ThemeLength.points(css: css) == nil)
    }

    @Test(arguments: [
        ("3px", [3.0, 3, 3, 3]),
        ("2px 1px", [2, 1, 2, 1]),
        ("4px  5px 8px", [4, 5, 8, 5]),
        ("1px 2px calc(1px + 2px) 0", [1, 2, 3, 0]),
    ])
    func theSidesOfABoxAreRead(css: String, sides: [Double]) throws {
        let read = try #require(ThemeLength.sides(css: css))
        #expect([read.top, read.right, read.bottom, read.left] == sides)
    }

    @Test(arguments: ["", "auto", "4px auto", "1px 2px 3px 4px 5px"])
    func whatIsNotTheSidesOfABoxIsNotRead(css: String) {
        #expect(ThemeLength.sides(css: css) == nil)
    }

    @Test func aNumberHasNoUnit() {
        #expect(ThemeLength.unitless(css: " 1.25 ") == 1.25)
        #expect(ThemeLength.unitless(css: "calc(1 / 2)") == 0.5)
        #expect(ThemeLength.unitless(css: "1.25px") == nil)
        #expect(ThemeLength.unitless(css: "calc(1px * 2)") == nil)
        #expect(ThemeLength.unitless(css: "normal") == nil)
    }
}
