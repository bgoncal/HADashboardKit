import Foundation

/// A CSS `linear-gradient()` or `radial-gradient()`, with every colour's place worked out.
public struct ThemeGradient: Equatable, Hashable, Sendable {
    public var direction: ThemeGradientDirection
    public var stops: [ThemeGradientStop]

    public init(direction: ThemeGradientDirection, stops: [ThemeGradientStop]) {
        self.direction = direction
        self.stops = stops
    }

    /// Reads a gradient whose `var()`s are already followed. `nil` for one that repeats, is conic,
    /// or has a length or a colour that cannot be read: half a gradient is not drawn.
    public init?(css: String) {
        let isLinear: Bool
        let inner: String
        if let arguments = ThemeCSSList.arguments(of: "linear-gradient", in: css) {
            (isLinear, inner) = (true, arguments)
        } else if let arguments = ThemeCSSList.arguments(of: "radial-gradient", in: css) {
            (isLinear, inner) = (false, arguments)
        } else {
            return nil
        }
        var parts = ThemeCSSList.split(inner, at: ",")
        guard let first = parts.first else {
            return nil
        }
        var direction: ThemeGradientDirection = isLinear ? .angle(180) : .ellipse(center: .center)
        // A first part that is no colour says how the gradient runs.
        if Self.stop(first) == nil {
            guard let read = isLinear ? Self.linearDirection(first) : Self.radialDirection(first) else {
                return nil
            }
            direction = read
            parts.removeFirst()
        }
        let stops = parts.map(Self.stop)
        guard stops.count >= 2, !stops.contains(where: { $0 == nil }) else {
            return nil
        }
        self.init(direction: direction, stops: Self.placed(stops.compactMap { $0 }))
    }

    // MARK: - Direction

    private static func linearDirection(_ text: String) -> ThemeGradientDirection? {
        let words = ThemeCSSList.split(text.lowercased(), at: " ")
        if words.first == "to" {
            let sides = Array(words.dropFirst())
            switch sides {
            case ["top"]: return .angle(0)
            case ["right"]: return .angle(90)
            case ["bottom"]: return .angle(180)
            case ["left"]: return .angle(270)
            default:
                guard sides.count == 2, !sides.contains("center") else {
                    return nil
                }
                return ThemeBackgroundPosition(words: sides).map(ThemeGradientDirection.corner)
            }
        }
        guard words.count == 1, let angle = words.first else {
            return nil
        }
        for (unit, scale) in [("deg", 1.0), ("turn", 360.0), ("grad", 0.9), ("rad", 180 / Double.pi)]
            where angle.hasSuffix(unit) {
            guard let number = Double(angle.dropLast(unit.count)), number.isFinite else {
                return nil
            }
            return .angle(number * scale)
        }
        return nil
    }

    /// `circle at top left`, with the size CSS gives it when none is said: up to the furthest corner.
    private static func radialDirection(_ text: String) -> ThemeGradientDirection? {
        var words = ThemeCSSList.split(text.lowercased(), at: " ")
        var isCircle = false
        var center = ThemeBackgroundPosition.center
        if let place = words.firstIndex(of: "at") {
            guard let read = ThemeBackgroundPosition(words: Array(words[(place + 1)...])) else {
                return nil
            }
            center = read
            words.removeSubrange(place...)
        }
        for word in words {
            switch word {
            case "circle": isCircle = true
            case "ellipse", "farthest-corner": break
            default: return nil
            }
        }
        return isCircle ? .circle(center: center) : .ellipse(center: center)
    }

    // MARK: - Colours

    private typealias Stop = (color: ThemeColor, location: Double?)

    private static func stop(_ text: String) -> Stop? {
        let words = ThemeCSSList.split(text, at: " ")
        guard (1 ... 2).contains(words.count), let color = ThemeColor(css: words[0]) else {
            return nil
        }
        guard words.count == 2 else {
            return (color, nil)
        }
        if words[1] == "0" {
            return (color, 0)
        }
        guard words[1].hasSuffix("%"), let percent = Double(words[1].dropLast()), percent.isFinite else {
            return nil
        }
        return (color, percent / 100)
    }

    /// Gives the colours that say no place one: the ends at the ends, the rest evenly between
    /// their neighbours, and none before the one it follows.
    private static func placed(_ stops: [Stop]) -> [ThemeGradientStop] {
        var locations = stops.map(\.location)
        locations[0] = locations[0] ?? 0
        locations[locations.count - 1] = locations[locations.count - 1] ?? 1
        var previous = 0
        for index in locations.indices.dropFirst() {
            guard let location = locations[index] else {
                continue
            }
            let start = locations[previous] ?? 0
            for gap in (previous + 1) ..< max(index, previous + 1) {
                locations[gap] = start + (location - start) * Double(gap - previous) / Double(index - previous)
            }
            previous = index
        }
        var latest = -Double.infinity
        return zip(stops, locations).map { stop, location in
            latest = max(latest, location ?? 0)
            return ThemeGradientStop(color: stop.color, location: latest)
        }
    }
}
