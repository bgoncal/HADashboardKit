import Foundation

/// One picture or gradient of a CSS `background`, and how it is laid out.
public struct ThemeBackgroundLayer: Equatable, Hashable, Sendable {
    public enum Content: Equatable, Hashable, Sendable {
        /// The address of a picture, as it was written.
        case picture(String)
        case gradient(ThemeGradient)
    }

    public var content: Content
    public var size: ThemeBackgroundSize
    public var position: ThemeBackgroundPosition
    public var repeats: Bool

    public init(
        content: Content,
        size: ThemeBackgroundSize = .auto,
        position: ThemeBackgroundPosition = ThemeBackgroundPosition(x: 0, y: 0),
        repeats: Bool = true
    ) {
        self.content = content
        self.size = size
        self.position = position
        self.repeats = repeats
    }
}
