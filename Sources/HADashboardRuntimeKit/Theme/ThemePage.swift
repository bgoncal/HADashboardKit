import Foundation

/// What is behind one of a dashboard's views, worked out of the view's own background, the
/// dashboard's and the theme's, in the order the frontend's `hui-view-background` goes by.
public struct ThemePage: Equatable, Hashable, Sendable {
    /// The colour of the page under the pictures and gradients.
    public let color: ThemeColor
    /// The colour of the page when none of them could be drawn, on which see-through cards still
    /// stand out.
    public let fallbackColor: ThemeColor
    /// The pictures and gradients, the one in front first. Empty when there are none, or when the
    /// background could not be read.
    public let layers: [ThemeBackgroundLayer]
    /// How much of them shows over the page, 0 to 1.
    public let opacity: Double
    /// Whether they stay where they are while the page scrolls over them.
    public let isFixed: Bool
    /// Whether there is a background that could not be read: the page is then drawn in
    /// ``fallbackColor``.
    public let isUnreadable: Bool

    /// - Parameter background: the view's, or the dashboard's for a view that has none.
    public init(theme: ResolvedTheme, background: HADashboardBackground? = nil) {
        let page = theme.pageColor
        let read: ThemeBackground?
        let isDeclared: Bool
        // One that is neither CSS nor has a picture says nothing, and leaves it to the theme.
        if let background, background.css?.isEmpty == false || background.image?.source?.isEmpty == false {
            isDeclared = true
            read = ThemeBackground(config: background, theme: theme)
        } else {
            let css = theme.viewBackgroundCSS
            isDeclared = css != nil
            read = css.flatMap(ThemeBackground.init(css:))
        }
        let color = read?.color.map { $0.composited(over: page) } ?? page
        self.color = color
        self.fallbackColor = theme.pageColorWithoutBackground(over: color)
        self.layers = read?.layers ?? []
        self.opacity = read?.opacity ?? 1
        self.isFixed = read?.isFixed ?? false
        self.isUnreadable = isDeclared && read == nil
    }

    /// The addresses of the pictures in it, in order.
    public var pictures: [String] {
        layers.compactMap { layer in
            if case let .picture(address) = layer.content { address } else { nil }
        }
    }
}
