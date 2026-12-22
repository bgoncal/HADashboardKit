import Foundation
import HADashboardUIKit

/// What ``DashboardsPreviewServer`` starts with, in the shapes a server sends them (captured from
/// Home Assistant 2026.12 and cut down).
enum DashboardsPreviewFixtures {
    static let dashboards: [HADashboardValue] = [
        [
            "id": "rooms", "url_path": "lovelace-rooms", "title": "Rooms", "icon": "mdi:floor-plan",
            "mode": "storage", "require_admin": false, "show_in_sidebar": true,
        ],
        [
            "id": "wall_tablet", "url_path": "wall-tablet", "title": "Wall tablet", "icon": "mdi:tablet",
            "mode": "yaml", "filename": "wall.yaml", "require_admin": true, "show_in_sidebar": false,
        ],
        [
            "id": "map", "url_path": "map", "title": "Map", "icon": "mdi:map", "mode": "storage",
            "require_admin": false, "show_in_sidebar": true,
        ],
    ]

    static let panels: [String: HADashboardValue] = [
        "home": panel("home", component: "home", icon: "mdi:home", title: "home"),
        "light": panel("light", component: "light", icon: "mdi:lamps", title: "light"),
        "security": panel("security", component: "security", icon: "mdi:security", title: "security"),
        "climate": panel("climate", component: "climate", icon: "mdi:home-thermometer", title: "climate"),
        "energy": panel("energy", component: "energy", icon: "mdi:lightning-bolt", title: "energy"),
        "maintenance": panel(
            "maintenance",
            component: "maintenance",
            icon: "mdi:wrench",
            title: "maintenance",
            isVisibleByDefault: false
        ),
        "lovelace-rooms": panel("lovelace-rooms", component: "lovelace", icon: "mdi:floor-plan", title: "Rooms"),
        "map": panel("map", component: "lovelace", icon: "mdi:map", title: "Map"),
        "logbook": panel("logbook", component: "logbook", icon: "mdi:format-list-bulleted-type", title: "logbook"),
        "history": panel("history", component: "history", icon: "mdi:chart-box", title: "history"),
        "todo": panel("todo", component: "todo", icon: "mdi:clipboard-list", title: "todo"),
        "config": panel("config", component: "config", icon: "mdi:cog", title: "config", requiresAdmin: true),
        "profile": panel("profile", component: "profile", icon: nil, title: nil),
    ]

    static let resources: [HADashboardValue] = [
        ["id": "a1", "type": "module", "url": "/hacsfiles/mini-graph-card/mini-graph-card-bundle.js"],
        ["id": "b2", "type": "css", "url": "/local/fonts.css"],
        ["id": "c3", "type": "js", "url": "/local/legacy-card.js"],
    ]

    private static func panel(
        _ urlPath: String,
        component: String,
        icon: String?,
        title: String?,
        requiresAdmin: Bool = false,
        isVisibleByDefault: Bool = true
    ) -> HADashboardValue {
        [
            "component_name": .string(component),
            "icon": icon.map(HADashboardValue.string) ?? .null,
            "title": title.map(HADashboardValue.string) ?? .null,
            "default_visible": .bool(isVisibleByDefault),
            "config": .null,
            "url_path": .string(urlPath),
            "require_admin": .bool(requiresAdmin),
            "config_panel_domain": .null,
            "show_in_sidebar": true,
        ]
    }
}
