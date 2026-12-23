import Foundation

/// CSS's `color-mix()`: two colours mixed in a colour space, in the shares they are given.
enum ThemeColorMix {
    /// The colour spaces themes mix in.
    private enum Space: String {
        case srgb
        case oklab
        case oklch
    }

    /// Less chroma than this is a grey, which has no hue of its own: a mix with white keeps the
    /// other's.
    private static let achromaticChroma = 0.00004

    /// Reads `color-mix(in oklch, red 80%, white)`. `nil` when a colour or the space cannot be read.
    static func color(css: String) -> ThemeColor? {
        guard let arguments = ThemeCSSList.arguments(of: "color-mix", in: css) else {
            return nil
        }
        let parts = ThemeCSSList.split(arguments, at: ",")
        guard parts.count == 3 else {
            return nil
        }
        let method = ThemeCSSList.split(parts[0], at: " ")
        // `shorter hue` is what the browser does without being told.
        guard method.first == "in", method.count == 2 || Array(method.dropFirst(2)) == ["shorter", "hue"],
              let space = Space(rawValue: method[1]),
              let first = share(parts[1]), let second = share(parts[2]) else {
            return nil
        }
        var one = first.share ?? second.share.map { 1 - $0 } ?? 0.5
        var two = second.share ?? 1 - one
        let sum = one + two
        guard sum > 0 else {
            return nil
        }
        one /= sum
        two /= sum
        var mixed = mix((first.color, one), (second.color, two), in: space)
        // Shares that do not add up to a whole leave the rest see-through.
        mixed.alpha *= min(sum, 1)
        return mixed
    }

    /// A colour with its percentage before or after it, if it has one.
    private static func share(_ text: String) -> (color: ThemeColor, share: Double?)? {
        var words = ThemeCSSList.split(text, at: " ")
        var share: Double?
        if let index = words.firstIndex(where: { $0.hasSuffix("%") }) {
            guard let percent = Double(words.remove(at: index).dropLast()), (0 ... 100).contains(percent) else {
                return nil
            }
            share = percent / 100
        }
        guard words.count == 1, let color = ThemeColor(css: words[0]) else {
            return nil
        }
        return (color, share)
    }

    private static func mix(
        _ first: (color: ThemeColor, share: Double),
        _ second: (color: ThemeColor, share: Double),
        in space: Space
    ) -> ThemeColor {
        let alpha = first.color.alpha * first.share + second.color.alpha * second.share
        guard alpha > 0 else {
            return ThemeColor(red: 0, green: 0, blue: 0, alpha: 0)
        }
        // Each counts for as much as it can be seen.
        func blend(_ one: Double, _ two: Double) -> Double {
            (one * first.color.alpha * first.share + two * second.color.alpha * second.share) / alpha
        }
        var mixed: ThemeColor
        switch space {
        case .srgb:
            mixed = ThemeColor(
                red: blend(first.color.red, second.color.red),
                green: blend(first.color.green, second.color.green),
                blue: blend(first.color.blue, second.color.blue)
            )
        case .oklab:
            let one = lab(first.color), two = lab(second.color)
            let a = blend(one.a, two.a), b = blend(one.b, two.b)
            mixed = ThemeColorMath.color((
                l: blend(one.l, two.l),
                c: (a * a + b * b).squareRoot(),
                h: atan2(b, a) * 180 / .pi
            ))
        case .oklch:
            let one = ThemeColorMath.oklch(first.color), two = ThemeColorMath.oklch(second.color)
            mixed = ThemeColorMath.color((
                l: blend(one.l, two.l),
                c: blend(one.c, two.c),
                h: hue(one, two, share: second.share)
            ))
        }
        mixed.alpha = alpha
        return mixed
    }

    private static func lab(_ color: ThemeColor) -> (l: Double, a: Double, b: Double) {
        let color = ThemeColorMath.oklch(color)
        return (color.l, color.c * cos(color.h * .pi / 180), color.c * sin(color.h * .pi / 180))
    }

    /// The hue between two, the short way round. A grey has none, and takes the other's.
    private static func hue(_ one: ThemeColorMath.Oklch, _ two: ThemeColorMath.Oklch, share: Double) -> Double {
        if one.c < achromaticChroma {
            return two.h
        }
        if two.c < achromaticChroma {
            return one.h
        }
        var way = two.h - one.h
        if way > 180 {
            way -= 360
        } else if way < -180 {
            way += 360
        }
        return one.h + way * share
    }
}
