import Foundation

extension ResolvedTheme {
    /// What the theme puts behind a view without a background of its own, as it wrote it:
    /// `--lovelace-background`, else `--ha-panel-background`. `nil` when it sets neither.
    var viewBackgroundCSS: String? {
        for name in ["lovelace-background", "ha-panel-background"] {
            if let value = value(of: name), !value.isEmpty {
                return value
            }
        }
        return nil
    }

    /// `--primary-background-color`, the frontend's own when the theme's cannot be read.
    var pageColor: ThemeColor {
        let defaults: ResolvedTheme = isDark ? .dark : .light
        return color(of: "primary-background-color") ?? defaults.color(of: "primary-background-color")
            ?? ThemeColor(red: 0, green: 0, blue: 0)
    }

    /// A page's colour when the picture or gradient that belongs over it is missing: moved away
    /// from the cards' own as far as it takes for the cards to stand out.
    ///
    /// A theme with see-through cards counts on what is behind them. Without it a card that is
    /// four parts white in ten, on a page that is nearly white, cannot be told from the page. A
    /// card with nothing of its own but a border is told by that. How different the two have to be
    /// is about what the frontend's own cards are from its page in dark mode.
    func pageColorWithoutBackground(over page: ThemeColor) -> ThemeColor {
        let card = [
            color(of: "ha-card-background") ?? color(of: "card-background-color"),
            color(of: "ha-card-border-color") ?? color(of: "divider-color"),
        ].compactMap { $0 }.first { $0.alpha > 0 }
        guard let card, card.alpha < 1 else {
            return page
        }
        let pageLab = ThemeColorMath.lab(page)
        func difference(from candidate: ThemeColor) -> Double {
            abs(ThemeColorMath.lab(card.composited(over: candidate)).l - ThemeColorMath.lab(candidate).l)
        }
        // Away from the card first. A page that is nearly black already has nowhere to go that
        // way, and goes the other.
        let away: Double = ThemeColorMath.lab(card.opaque).l >= pageLab.l ? -1 : 1
        var best = page
        for direction in [away, -away] {
            for step in 0 ... Self.maximumPageSteps {
                let lightness = pageLab.l + direction * Double(step) * Self.pageStep
                guard (0 ... 100).contains(lightness) else {
                    break
                }
                let candidate = step == 0 ? page : ThemeColorMath.color((l: lightness, a: pageLab.a, b: pageLab.b))
                if difference(from: candidate) >= Self.minimumDifference {
                    return candidate
                }
                if difference(from: candidate) > difference(from: best) {
                    best = candidate
                }
            }
        }
        return best
    }

    /// How far apart in lightness a card and the page have to be, of 100.
    static let minimumDifference = 5.0
    private static let pageStep = 2.0
    /// No further than this, so that the text over the page can still be read.
    private static let maximumPageSteps = 12
}
