import Foundation

/// What the pages a link can lead to are called, and the headings they are picked under. English
/// by default, as the frontend writes them (`panel.*`, `ui.components.navigation-picker.*`).
public struct NavigationPageStrings: Sendable {
    /// The names of the built-in panels, by their address.
    public var panelTitles: [String: String] = [
        "home": "Overview", "light": "Lights", "security": "Security", "climate": "Climate", "energy": "Energy",
        "maintenance": "Maintenance", "map": "Map", "logbook": "Activity", "history": "History",
        "todo": "To-do lists", "calendar": "Calendar", "media-browser": "Media", "config": "Settings",
        "profile": "Profile", "lovelace": "Overview",
    ]
    public var routeTitles: [NavigationConfigRoute: String] = [
        .automation: "Automations", .scene: "Scenes", .script: "Scripts", .tools: "Tools",
        .integrations: "Integrations", .devices: "Devices", .entities: "Entities",
    ]
    public var groupTitles: [NavigationPageGroup: String] = [
        .dashboards: "Dashboards", .views: "Views", .apps: "Apps", .otherRoutes: "Other routes",
    ]
    /// `ui.panel.lovelace.editor.action-editor.actions.assist`.
    public var assist = "Assist"

    public init() {}

    /// What the frontend calls a panel by the title the server gives it (`panel.<title>`), `nil`
    /// for a title that is the user's own words.
    ///
    /// The server's titles are the panels' addresses but for two.
    func panelTitle(for title: String) -> String? {
        Self.panelTitle(for: title, in: panelTitles)
    }

    /// The same, for whoever has the panels' names by their address (`panelTitles`).
    public static func panelTitle(for title: String, in panelTitles: [String: String]) -> String? {
        switch title {
        case "states": panelTitles["lovelace"]
        case "media_browser": panelTitles["media-browser"]
        default: panelTitles[title]
        }
    }
}
