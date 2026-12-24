import Foundation

/// What a page has behind it, read from a CSS `background`: a colour, and over it any number of
/// pictures and gradients. The frontend hands the whole value to the browser; this reads the part
/// of the language dashboards and themes write.
public struct ThemeBackground: Equatable, Hashable, Sendable {
    public var color: ThemeColor?
    /// The one in front first.
    public var layers: [ThemeBackgroundLayer]
    /// How much of it shows over the page, 0 to 1.
    public var opacity: Double
    /// Whether the layers stay where they are while the page scrolls over them, rather than being
    /// laid out over all of the page and scrolling with it.
    public var isFixed: Bool

    public init(
        color: ThemeColor? = nil,
        layers: [ThemeBackgroundLayer] = [],
        opacity: Double = 1,
        isFixed: Bool = false
    ) {
        self.color = color
        self.layers = layers
        self.opacity = opacity
        self.isFixed = isFixed
    }

    /// Reads a `background` value with its `var()`s already followed: comma-separated layers, each
    /// a `url()`, a gradient or nothing, with its position, size, repeat and attachment in any
    /// order, and a colour in the last. `nil` when any of it cannot be read.
    ///
    /// One layer that is `fixed` fixes them all, as in the frontend, which looks for the word
    /// anywhere in the value.
    public init?(css: String) {
        let parts = ThemeCSSList.split(css, at: ",")
        guard !parts.isEmpty else {
            return nil
        }
        var color: ThemeColor?
        var layers: [ThemeBackgroundLayer] = []
        var isFixed = false
        for (index, part) in parts.enumerated() {
            guard let read = Self.layer(part) else {
                return nil
            }
            if let ownColor = read.color {
                // Only the one furthest back can have a colour.
                guard index == parts.count - 1 else {
                    return nil
                }
                color = ownColor
            }
            if let layer = read.layer {
                layers.append(layer)
            }
            isFixed = isFixed || read.isFixed
        }
        self.init(color: color, layers: layers, isFixed: isFixed)
    }

    /// Reads what a dashboard or a view is configured with: the CSS it was written as, or a
    /// picture and its layout, which is centred, covers the page and is not repeated unless it
    /// says otherwise. `nil` for one without a picture or that cannot be read.
    public init?(config: HADashboardBackground, theme: ResolvedTheme) {
        if let css = config.css {
            if css.hasPrefix(Self.mediaSourcePrefix) {
                // A media source alone is, in the frontend, replaced by its address, which no
                // browser takes as a `background`: nothing is drawn.
                return nil
            }
            guard let value = theme.value(css: css), let background = ThemeBackground(css: value) else {
                return nil
            }
            self = background
            return
        }
        guard let picture = config.image?.source, !picture.isEmpty else {
            return nil
        }
        let words = config.alignment.flatMap { $0 == .unknown ? nil : $0.rawValue.split(separator: " ") } ?? []
        let size: ThemeBackgroundSize = switch config.size {
        case .auto: .auto
        case .contain: .contain
        case .cover, .unknown, nil: .cover
        }
        self.init(
            layers: [ThemeBackgroundLayer(
                content: .picture(picture),
                size: size,
                position: ThemeBackgroundPosition(words: words.map(String.init)) ?? .center,
                repeats: config.repeat == .repeat
            )],
            // The frontend ignores a zero, which would hide the picture it was set for.
            opacity: config.opacity.flatMap { $0 > 0 ? min($0 / 100, 1) : nil } ?? 1,
            isFixed: config.attachment == .fixed
        )
    }

    // MARK: - Reading

    private static let mediaSourcePrefix = "media-source://"

    /// What one of the comma-separated parts says.
    private struct Part {
        var layer: ThemeBackgroundLayer?
        var color: ThemeColor?
        var isFixed: Bool
    }

    private static func layer(_ text: String) -> Part? {
        var content: ThemeBackgroundLayer.Content?
        var color: ThemeColor?
        var repeats = true
        var isFixed = false
        var position: [String] = []
        var size: [String] = []
        var isAfterSlash = false
        // `center/cover` is the same as `center / cover`.
        for word in words(of: text) {
            let lowercased = word.lowercased()
            switch lowercased {
            case "/":
                guard !isAfterSlash, !position.isEmpty else {
                    return nil
                }
                isAfterSlash = true
            case "no-repeat": repeats = false
            case "repeat", "repeat-x", "repeat-y", "space", "round": repeats = true
            case "fixed": isFixed = true
            case "scroll", "local", "border-box", "padding-box", "content-box", "none": break
            case "auto", "cover", "contain":
                guard isAfterSlash else {
                    return nil
                }
                size.append(lowercased)
            case "center", "top", "bottom", "left", "right": position.append(lowercased)
            case let value where value.hasSuffix("%") && !value.contains("("):
                if isAfterSlash {
                    size.append(value)
                } else {
                    position.append(value)
                }
            default:
                if content == nil, let address = address(word) {
                    content = .picture(address)
                } else if content == nil, let gradient = ThemeGradient(css: word) {
                    content = .gradient(gradient)
                } else if color == nil, let read = ThemeColor(css: word) {
                    color = read
                } else {
                    return nil
                }
            }
        }
        guard let content else {
            // A colour, or `none`.
            return Part(color: color, isFixed: isFixed)
        }
        var layer = ThemeBackgroundLayer(content: content, repeats: repeats)
        if !position.isEmpty {
            guard let read = ThemeBackgroundPosition(words: position) else {
                return nil
            }
            layer.position = read
        }
        if isAfterSlash {
            guard let read = ThemeBackgroundSize(words: size) else {
                return nil
            }
            layer.size = read
        }
        return Part(layer: layer, color: color, isFixed: isFixed)
    }

    private static func words(of text: String) -> [String] {
        ThemeCSSList.split(text, at: " ").flatMap { word -> [String] in
            guard word.count > 1, !word.contains("("), word.contains("/") else {
                return [word]
            }
            var parts: [String] = []
            for (index, part) in word.split(separator: "/", omittingEmptySubsequences: false).enumerated() {
                if index > 0 {
                    parts.append("/")
                }
                if !part.isEmpty {
                    parts.append(String(part))
                }
            }
            return parts
        }
    }

    /// The address in a `url()`, with or without quotes.
    private static func address(_ word: String) -> String? {
        guard var inner = ThemeCSSList.arguments(of: "url", in: word) else {
            return nil
        }
        if let quote = inner.first, quote == "'" || quote == "\"" {
            guard inner.count > 1, inner.last == quote else {
                return nil
            }
            inner = String(inner.dropFirst().dropLast())
        }
        return inner.isEmpty ? nil : inner
    }
}
