import Foundation

/// One colour of a gradient and where along it the colour is, 0 to 1.
public struct ThemeGradientStop: Equatable, Hashable, Sendable {
    public var color: ThemeColor
    public var location: Double

    public init(color: ThemeColor, location: Double) {
        self.color = color
        self.location = location
    }
}
