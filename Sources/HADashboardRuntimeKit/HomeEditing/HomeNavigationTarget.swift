import Foundation

/// A page a shortcut can lead to, as the frontend's navigation picker lists it: its address, what
/// it is called, its icon and the heading it is under. ``NavigationPages`` lists them.
public struct HomeNavigationTarget: Equatable, Identifiable, Sendable {
    public let path: String
    public let label: String
    /// The icon by its Material Design name, when the page has one.
    public let icon: String?
    public let group: NavigationPageGroup

    public var id: String { path }

    public init(path: String, label: String, icon: String? = nil, group: NavigationPageGroup = .dashboards) {
        self.path = path
        self.label = label
        self.icon = icon
        self.group = group
    }
}
