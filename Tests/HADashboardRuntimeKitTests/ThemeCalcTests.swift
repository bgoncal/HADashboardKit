@testable import HADashboardRuntimeKit
import Testing

/// The arithmetic a theme writes in a `calc()`.
struct ThemeCalcTests {
    @Test(arguments: [
        ("calc(16px * 1.5)", 24.0),
        ("calc(2 * 4px)", 8.0),
        ("CALC( 4px+ 0px )", nil),
        ("calc(4px + 1rem)", 18.0),
        ("calc(10px - 2px - 3px)", 5.0),
        ("calc(10px - (2px - 3px))", 11.0),
        ("calc(2px + 3 * 4px)", 14.0),
        ("calc(calc(8px * 2) / 4)", 4.0),
        ("calc(-1 * 3px)", -3.0),
        ("calc(3px*2)", 6.0),
    ] as [(String, Double?)])
    func aLengthIsCounted(css: String, points: Double?) {
        #expect(ThemeCalc.value(css: css) == points.map { ThemeCalc.Value(amount: $0, isLength: true) })
    }

    @Test func aNumberStaysANumber() {
        #expect(ThemeCalc.value(css: "calc(3 / 2)") == ThemeCalc.Value(amount: 1.5, isLength: false))
        #expect(ThemeCalc.value(css: "calc((1 + 2) * 3)") == ThemeCalc.Value(amount: 9, isLength: false))
    }

    @Test(arguments: [
        "", "4px", "calc()", "calc(4px", "calc(4px 2px)", "calc(4px + 2)", "calc(4px * 2px)", "calc(4 / 2px)",
        "calc(4px / 0)", "calc(1px+2px)", "calc(1px -2px)", "calc(100% - 4px)", "calc(1vw + 4px)", "calc(* 2)",
        "calc(2px *)", "calc(min(4px, 2px) * 2)", "calc((1px + 2px)", "calc(1px) + 2px)", "calc(var(--space) * 2)",
    ])
    func whatCannotBeCountedIsNotRead(css: String) {
        #expect(ThemeCalc.value(css: css) == nil)
    }

    /// A theme is somebody else's text: parentheses without end are refused, not followed.
    @Test func parenthesesHaveALimit() {
        func nested(_ depth: Int) -> String {
            "calc(" + String(repeating: "(", count: depth) + "4px" + String(repeating: ")", count: depth) + ")"
        }
        #expect(ThemeCalc.value(css: nested(20)) == ThemeCalc.Value(amount: 4, isLength: true))
        #expect(ThemeCalc.value(css: nested(100_000)) == nil)
    }
}
