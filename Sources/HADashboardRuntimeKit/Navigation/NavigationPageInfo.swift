import Foundation

/// What a page is called and drawn with, for a link to it with no words or icon of its own.
public struct NavigationPageInfo: Equatable, Sendable {
    public let label: String
    /// The icon by its Material Design name.
    public let icon: String

    public init(label: String, icon: String) {
        self.label = label
        self.icon = icon
    }
}
