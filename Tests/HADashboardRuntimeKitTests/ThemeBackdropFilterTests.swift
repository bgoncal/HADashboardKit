@testable import HADashboardRuntimeKit
import Testing

/// A theme's `backdrop-filter`, read as the browser reads it.
struct ThemeBackdropFilterTests {
    @Test func noneIsAFilterWithoutSteps() {
        #expect(ThemeBackdropFilter(css: " None ") == ThemeBackdropFilter(steps: []))
    }

    /// Frosted Glass's card.
    @Test func theFunctionsAreReadInOrder() {
        #expect(
            ThemeBackdropFilter(css: "blur(8px) saturate(1.25) contrast(1)")
                == ThemeBackdropFilter(steps: [.blur(8), .saturate(1.25), .contrast(1)])
        )
    }

    @Test func anAmountMayBeAPercentageOrLeftOut() {
        #expect(ThemeBackdropFilter(css: "brightness(68%)") == ThemeBackdropFilter(steps: [.brightness(0.68)]))
        #expect(
            ThemeBackdropFilter(css: "saturate() blur()") == ThemeBackdropFilter(steps: [.saturate(1), .blur(0)])
        )
    }

    /// Frosted Glass's dialog, once its `var()`s are followed.
    @Test func aBlurMayBeAProduct() {
        #expect(
            ThemeBackdropFilter(css: "blur(18px) saturate(1.2) blur(calc(0 * 4px))")
                == ThemeBackdropFilter(steps: [.blur(18), .saturate(1.2), .blur(0)])
        )
        #expect(ThemeBackdropFilter(css: "blur(calc(4px*2*1.5))") == ThemeBackdropFilter(steps: [.blur(12)]))
    }

    @Test(arguments: [
        "", "8px", "blur(8)", "blur(-2px)", "blur(calc(4px + 2px))", "blur(calc(4px * 2px))", "blur(calc(2 * 3))",
        "saturate(-1)", "saturate(lots)", "blur(8px) hue-rotate(90deg)", "blur(8px) url(#glass)", "blur(var(--nowhere))",
    ])
    func whatCannotBeReadIsNotAFilter(css: String) {
        #expect(ThemeBackdropFilter(css: css) == nil)
    }
}
