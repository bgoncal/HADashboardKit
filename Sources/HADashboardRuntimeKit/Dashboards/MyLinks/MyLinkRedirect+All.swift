import Foundation

// Written from `getMyRedirects()` of the frontend's `src/panels/my/ha-panel-my.ts`, in its order.
// The parameter lists the frontend shares between redirects are shared here under the same names.
extension MyLinkRedirect {
    /// Every redirect the frontend knows, in the order it writes them.
    public static let all: [MyLinkRedirect] = [
        MyLinkRedirect(
            "application_credentials",
            to: "/config/application_credentials",
            params: applicationCredentialsTableParams
        ),
        MyLinkRedirect("tools_assist", to: "/config/tools/assist"),
        MyLinkRedirect("tools_debug", to: "/config/tools/debug"),
        MyLinkRedirect("tools_states", to: "/config/tools/state", params: toolsStateParams),
        MyLinkRedirect("tools_action_history", to: "/config/tools/action-history", component: "logbook"),
        MyLinkRedirect("tools_actions", to: "/config/tools/action"),
        MyLinkRedirect(
            "tools_perform_action",
            to: "/config/tools/action",
            params: [MyLinkParameter("service", .string)]
        ),
        MyLinkRedirect("tools_template", to: "/config/tools/template"),
        MyLinkRedirect("tools_events", to: "/config/tools/event"),
        MyLinkRedirect("tools_statistics", to: "/config/tools/statistics", params: statisticsTableParams),
        MyLinkRedirect("tools_yaml", to: "/config/tools/yaml"),
        MyLinkRedirect("developer_assist", to: "/config/tools/assist"),
        MyLinkRedirect("developer_debug", to: "/config/tools/debug"),
        MyLinkRedirect("developer_states", to: "/config/tools/state", params: toolsStateParams),
        MyLinkRedirect("developer_services", to: "/config/tools/action"),
        MyLinkRedirect(
            "developer_call_service",
            to: "/config/tools/action",
            params: [MyLinkParameter("service", .string)]
        ),
        MyLinkRedirect("developer_template", to: "/config/tools/template"),
        MyLinkRedirect("developer_events", to: "/config/tools/event"),
        MyLinkRedirect("developer_statistics", to: "/config/tools/statistics"),
        MyLinkRedirect("server_controls", to: "/config/tools/yaml"),
        MyLinkRedirect(
            "calendar",
            to: "/calendar",
            component: "calendar",
            params: MyLinkParameter.optional(
                "add_event", "entity_id", "summary", "start", "end", "description", "location", "rrule"
            )
        ),
        MyLinkRedirect(
            "todo",
            to: "/todo",
            component: "todo",
            params: MyLinkParameter.optional("add_item", "entity_id", "summary", "description", "due")
        ),
        MyLinkRedirect("companion_app", to: "#external-app-configuration"),
        MyLinkRedirect("config", to: "/config/dashboard"),
        MyLinkRedirect("link", to: "/config/cloud", component: "cloud"),
        MyLinkRedirect("cloud", to: "/config/cloud", component: "cloud"),
        MyLinkRedirect(
            "config_flow_start",
            to: "/config/integrations/dashboard/add",
            params: [MyLinkParameter("domain", .string)]
        ),
        MyLinkRedirect("brand", to: "/config/integrations/dashboard/add", params: [MyLinkParameter("brand", .string)]),
        MyLinkRedirect(
            "integration",
            to: "/config/integrations/integration",
            params: [MyLinkParameter("domain", .string), MyLinkParameter("search", .optionalString)]
        ),
        MyLinkRedirect(
            "integrations",
            to: "/config/integrations/dashboard",
            params: MyLinkParameter.optional("search", "status")
        ),
        MyLinkRedirect("config_mqtt", to: "/config/mqtt", component: "mqtt"),
        MyLinkRedirect("config_zha", to: "/config/zha/dashboard", component: "zha"),
        MyLinkRedirect("config_zwave_js", to: "/config/zwave_js/dashboard", component: "zwave_js"),
        MyLinkRedirect("config_matter", to: "/config/matter/dashboard", component: "matter"),
        MyLinkRedirect("config_thread", to: "/config/thread", component: "thread"),
        MyLinkRedirect("config_lorawan", to: "/config/lorawan/overview", component: "lorawan"),
        MyLinkRedirect(
            "lorawan_devices",
            to: "/config/lorawan/devices",
            component: "lorawan",
            params: lorawanDevicesParams
        ),
        MyLinkRedirect("add_zigbee_device", to: "/config/zha/add", component: "zha"),
        MyLinkRedirect("add_zwave_device", to: "/config/zwave_js/add", component: "zwave_js"),
        MyLinkRedirect("add_matter_device", to: "/config/matter/add", component: "matter"),
        MyLinkRedirect(
            "bluetooth_advertisement_monitor",
            to: "/config/bluetooth/advertisement-monitor",
            component: "bluetooth",
            params: bluetoothTableParams
        ),
        MyLinkRedirect(
            "bluetooth_connection_monitor",
            to: "/config/bluetooth/connection-monitor",
            component: "bluetooth",
            params: bluetoothTableParams
        ),
        MyLinkRedirect("bluetooth_visualization", to: "/config/bluetooth/visualization", component: "bluetooth"),
        MyLinkRedirect("config_ai", to: "/config/ai"),
        MyLinkRedirect("config_ai_task", to: "/config/ai"),
        MyLinkRedirect("config_bluetooth", to: "/config/bluetooth", component: "bluetooth"),
        MyLinkRedirect("config_connectivity", to: "/config/connectivity"),
        MyLinkRedirect("config_dhcp", to: "/config/dhcp", component: "dhcp", params: discoveryTableParams),
        MyLinkRedirect("config_energy", to: "/config/energy", component: "energy"),
        MyLinkRedirect("config_infrared", to: "/config/infrared"),
        MyLinkRedirect("config_modbus", to: "/config/modbus", component: "modbus"),
        MyLinkRedirect("config_radiofrequency", to: "/config/radio-frequency", component: "radio_frequency"),
        MyLinkRedirect("config_serial", to: "/config/serial", component: "usb"),
        MyLinkRedirect("config_ssdp", to: "/config/ssdp", component: "ssdp", params: discoveryTableParams),
        MyLinkRedirect("config_zeroconf", to: "/config/zeroconf", component: "zeroconf", params: discoveryTableParams),
        MyLinkRedirect("devices", to: "/config/devices/dashboard", params: devicesTableParams),
        MyLinkRedirect("entities", to: "/config/entities", params: entitiesTableParams),
        MyLinkRedirect("labels", to: "/config/labels", params: labelsTableParams),
        MyLinkRedirect("energy", to: "/energy", component: "energy"),
        MyLinkRedirect("areas", to: "/config/areas/dashboard"),
        MyLinkRedirect(
            "blueprint_import",
            to: "/config/blueprint/dashboard/import",
            component: "blueprint",
            params: [MyLinkParameter("blueprint_url", .url)]
        ),
        MyLinkRedirect(
            "blueprints",
            to: "/config/blueprint/dashboard",
            component: "blueprint",
            params: blueprintsTableParams
        ),
        MyLinkRedirect(
            "automations",
            to: "/config/automation/dashboard",
            component: "automation",
            params: automationsTableParams
        ),
        MyLinkRedirect("scenes", to: "/config/scene/dashboard", component: "scene", params: scenesTableParams),
        MyLinkRedirect("scripts", to: "/config/script/dashboard", component: "script", params: scriptsTableParams),
        MyLinkRedirect("helpers", to: "/config/helpers", params: helpersTableParams),
        MyLinkRedirect("labs", to: "/config/labs", params: MyLinkParameter.optional("domain", "preview_feature")),
        MyLinkRedirect("tags", to: "/config/tags", component: "tag", params: tagsTableParams),
        MyLinkRedirect("voice_assistants", to: "/config/voice-assistants"),
        MyLinkRedirect(
            "lovelace_dashboards",
            to: "/config/lovelace/dashboards",
            component: "lovelace",
            params: dashboardsTableParams
        ),
        MyLinkRedirect(
            "lovelace_resources",
            to: "/config/lovelace/resources",
            component: "lovelace",
            params: dashboardResourcesTableParams
        ),
        MyLinkRedirect(
            "oauth",
            to: "/auth/external/callback",
            leavesFrontend: true,
            params: [
                MyLinkParameter("error", .optionalString), MyLinkParameter("code", .optionalString),
                MyLinkParameter("state", .string)
            ]
        ),
        MyLinkRedirect("people", to: "/config/person", component: "person"),
        MyLinkRedirect("zones", to: "/config/zone", component: "zone"),
        MyLinkRedirect("users", to: "/config/users", params: usersTableParams),
        MyLinkRedirect("general", to: "/config/general"),
        MyLinkRedirect(
            "logs",
            to: "/config/logs",
            params: MyLinkParameter.optional("provider", "search", "integration", "level", "raw")
        ),
        MyLinkRedirect("repairs", to: "/config/repairs", component: "repairs"),
        MyLinkRedirect("info", to: "/config/info"),
        MyLinkRedirect("system_health", to: "/config/repairs?dialog=system-health"),
        MyLinkRedirect("hardware", to: "/config/hardware"),
        MyLinkRedirect("storage", to: "/config/storage"),
        MyLinkRedirect("network", to: "/config/network"),
        MyLinkRedirect("analytics", to: "/config/analytics"),
        MyLinkRedirect("updates", to: "/config/updates"),
        MyLinkRedirect("system_dashboard", to: "/config/system"),
        MyLinkRedirect("customize", to: "/config/dashboard"),
        MyLinkRedirect("profile_security", to: "/profile/security"),
        MyLinkRedirect("profile_preferences", to: "/profile/preferences"),
        MyLinkRedirect("profile_localization", to: "/profile/localization"),
        MyLinkRedirect("profile_browser", to: "/profile/browser"),
        MyLinkRedirect("profile", to: "/profile"),
        MyLinkRedirect("logbook", to: "/logbook", component: "logbook"),
        MyLinkRedirect("history", to: "/history", component: "history"),
        MyLinkRedirect("maintenance", to: "/maintenance"),
        MyLinkRedirect("overview", to: "/home/overview"),
        MyLinkRedirect("climate", to: "/climate"),
        MyLinkRedirect("lights", to: "/light"),
        MyLinkRedirect("security", to: "/security"),
        MyLinkRedirect("media_browser", to: "/media-browser", component: "media_source"),
        MyLinkRedirect("backup_list", to: "/config/backup/backups", component: "backup", params: backupsTableParams),
        MyLinkRedirect("backup_config", to: "/config/backup/settings", component: "backup"),
        MyLinkRedirect("backup", to: "/config/backup", component: "backup"),
        MyLinkRedirect("supervisor_snapshots", to: "/config/backup", component: "backup"),
        MyLinkRedirect("supervisor_backups", to: "/config/backup", component: "backup"),
        MyLinkRedirect("supervisor_system", to: "/config/system"),
        MyLinkRedirect("supervisor_logs", to: "/config/logs?provider=supervisor"),
        MyLinkRedirect("supervisor_info", to: "/config/info"),
        MyLinkRedirect("supervisor_store", to: "/config/apps/available", component: "hassio"),
        MyLinkRedirect("supervisor_apps", to: "/config/apps", component: "hassio"),
        MyLinkRedirect("supervisor_addons", to: "/config/apps", component: "hassio"),
        MyLinkRedirect("supervisor", to: "/config/apps", component: "hassio"),
        MyLinkRedirect(
            "supervisor_app",
            to: "/config/app",
            component: "hassio",
            params: [MyLinkParameter("app", .string)],
            optionalParams: [MyLinkParameter("repository_url", .url)]
        ),
        MyLinkRedirect(
            "supervisor_addon",
            to: "/config/app",
            component: "hassio",
            params: [MyLinkParameter("addon", .string)],
            optionalParams: [MyLinkParameter("repository_url", .url)]
        ),
        MyLinkRedirect(
            "supervisor_add_addon_repository",
            to: "/config/apps/available",
            component: "hassio",
            params: [MyLinkParameter("repository_url", .url)]
        ),
        MyLinkRedirect(
            "hacs_repository",
            to: "/marketplace/_my_redirect/hacs_repository",
            component: "marketplace",
            params: [
                MyLinkParameter("owner", .string), MyLinkParameter("repository", .string),
                MyLinkParameter("category", .optionalString)
            ]
        ),
        MyLinkRedirect(
            "marketplace_repository",
            to: "/marketplace/_my_redirect/marketplace_repository",
            component: "marketplace",
            params: [
                MyLinkParameter("owner", .string), MyLinkParameter("repository", .string),
                MyLinkParameter("category", .optionalString)
            ]
        ),
        MyLinkRedirect("marketplace_discover", to: "/marketplace/discover", component: "marketplace"),
        MyLinkRedirect(
            "marketplace_browse",
            to: "/marketplace/browse",
            component: "marketplace",
            params: marketplaceTableParams
        ),
        MyLinkRedirect(
            "marketplace_installed",
            to: "/marketplace/installed",
            component: "marketplace",
            params: marketplaceTableParams
        ),
        MyLinkRedirect("marketplace_repositories", to: "/marketplace/repositories", component: "marketplace")
    ]

    private static let usersTableParams = MyLinkParameter.optional("search", "sort", "direction", "group")

    private static let bluetoothTableParams = MyLinkParameter.optional("search", "sort", "direction", "group")

    private static let discoveryTableParams = MyLinkParameter.optional("search", "sort", "direction", "group")

    private static let marketplaceTableParams = MyLinkParameter.optional(
        "search", "type", "status", "source", "integration_category", "connectivity", "sort", "direction", "group"
    )

    private static let labelsTableParams = MyLinkParameter.optional("search", "sort", "direction")

    private static let helpersTableParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "floor", "area", "device", "label", "category", "assistants"
    )

    private static let lorawanDevicesParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "connection"
    )

    private static let scenesTableParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "floor", "area", "device", "entity", "label", "category",
        "assistants"
    )

    private static let scriptsTableParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "floor", "area", "device", "entity", "label", "category",
        "assistants", "blueprint"
    )

    private static let blueprintsTableParams = MyLinkParameter.optional("search", "sort", "direction", "group")

    private static let tagsTableParams = MyLinkParameter.optional("search", "sort", "direction")

    private static let statisticsTableParams = MyLinkParameter.optional("search", "sort", "direction", "group")

    private static let toolsStateParams = MyLinkParameter.optional(
        "search", "floor", "area", "area_match", "device", "device_match", "entity", "entity_match", "device_class",
        "device_class_match", "domain", "domain_match", "entity_domain", "entity_domain_match", "label",
        "label_match", "state", "state_match", "attribute", "open", "view", "sort", "direction", "sidebar",
        "filters", "no_area", "no_device", "no_device_class", "no_label"
    )

    private static let applicationCredentialsTableParams = MyLinkParameter.optional("search", "sort", "direction")

    private static let devicesTableParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "status", "floor", "area", "domain", "label", "config_entry",
        "sub_entry"
    )

    private static let entitiesTableParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "status", "floor", "area", "device", "device_class", "domain",
        "entity_domain", "label", "assistants", "config_entry", "sub_entry"
    )

    private static let automationsTableParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "floor", "area", "device", "entity", "label", "category",
        "assistants", "blueprint"
    )

    private static let backupsTableParams = MyLinkParameter.optional(
        "search", "sort", "direction", "group", "type", "location"
    )

    private static let dashboardsTableParams = MyLinkParameter.optional("search", "sort", "direction", "group")

    private static let dashboardResourcesTableParams = MyLinkParameter.optional("search", "sort", "direction")
}
