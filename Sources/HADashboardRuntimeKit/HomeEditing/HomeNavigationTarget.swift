import Foundation

/// A page a shortcut can lead to, as the frontend's navigation picker lists it: its address, what
/// it is called and its icon.
public struct HomeNavigationTarget: Equatable, Identifiable, Sendable {
    public let path: String
    public let label: String
    /// The icon by its Material Design name, when the page has one.
    public let icon: String?

    public var id: String { path }

    public init(path: String, label: String, icon: String? = nil) {
        self.path = path
        self.label = label
        self.icon = icon
    }

    /// The pages offered: the sidebar's panels by their titles, then the home's view of each area.
    ///
    /// - Parameters:
    ///   - panels: The sidebar's panels (`get_panels`).
    ///   - panelTitles: The frontend's words for the built-in panels, by the title the server
    ///     gives them (`panel.*`).
    ///   - areas: The areas' ids and names.
    public static func targets(
        panels: HADashboardValue?,
        panelTitles: [String: String],
        areas: [(id: String, name: String)]
    ) -> [HomeNavigationTarget] {
        let panelTargets = (panels?.objectValue ?? [:])
            .compactMap { urlPath, panel -> HomeNavigationTarget? in
                // What has no title is no page of its own: the profile, the settings' parts.
                guard let title = panel["title"]?.stringValue, !title.isEmpty else {
                    return nil
                }
                return HomeNavigationTarget(
                    path: "/\(urlPath)",
                    label: panelTitles[title] ?? title,
                    icon: panel["icon"]?.stringValue
                )
            }
            .sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
        let areaTargets = areas
            .map { HomeNavigationTarget(path: "/home/areas-\($0.id)", label: $0.name, icon: "mdi:texture-box") }
            .sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
        return panelTargets + areaTargets
    }

    /// What an address is called and drawn with when one of the pages offered: a shortcut with no
    /// label or icon of its own borrows them.
    public static func target(for path: String, in targets: [HomeNavigationTarget]) -> HomeNavigationTarget? {
        targets.first { $0.path == path }
    }
}
