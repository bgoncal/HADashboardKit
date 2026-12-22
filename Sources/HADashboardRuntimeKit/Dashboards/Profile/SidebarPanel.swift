import Foundation

/// A panel as the sidebar's editor lists it (`PanelInfo` of `get_panels`, with what the frontend
/// works out for `ha-items-display-editor`).
public struct SidebarPanel: Identifiable, Equatable, Sendable {
    public let urlPath: String
    /// As the server gives it: a dashboard's own title, or for a built-in panel the key of the
    /// frontend's word for it (`energy`). `nil` when the server gives none.
    public let title: String?
    /// `mdi:lightning-bolt`.
    public let icon: String?
    public let componentName: String?
    /// Whether everyone opens on it: it is shown first and cannot be hidden.
    public var isDefault: Bool

    public var id: String {
        urlPath
    }

    public init(
        urlPath: String,
        title: String? = nil,
        icon: String? = nil,
        componentName: String? = nil,
        isDefault: Bool = false
    ) {
        self.urlPath = urlPath
        self.title = title
        self.icon = icon
        self.componentName = componentName
        self.isDefault = isDefault
    }
}
