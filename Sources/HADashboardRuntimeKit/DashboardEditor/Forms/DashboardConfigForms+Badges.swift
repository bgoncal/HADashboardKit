import HADashboardKit

/// The badges of a view (`hui-entity-badge-editor`, `hui-alert-badge-editor`,
/// `hui-shortcut-badge-editor`).
@MainActor
extension DashboardConfigForms {
    static func badge(_ type: String, _ source: DashboardConfigFormSource) -> DashboardConfigForm? {
        switch type {
        case "entity": entityBadge(source, base: DashboardConfigMigrations.badge(source.config))
        case "state-label": entityBadge(source, base: DashboardConfigMigrations.stateLabelBadge(source.config))
        case "alert": alertBadge(source)
        case "shortcut": shortcutBadge(source)
        // The filter and the energy totals have only YAML, as custom badges do.
        default: nil
        }
    }

    private static func entityBadge(
        _ source: DashboardConfigFormSource,
        base: [String: HADashboardValue]
    ) -> DashboardConfigForm {
        let state = source.domain.map { DashboardEntityPresenter.defaultStateParts(forDomain: $0.rawValue) } ?? []
        let lines = [parts(base["label"]), parts(base["content"], default: state)]
        let time = timeFormat(entityId: source.entityId, entity: source.entity, lines: lines)
        return DashboardConfigForm(
            source,
            words: "badge.entity",
            base: base,
            defaults: ["type": "entity", "show_icon": true],
            tabs: [
                DashboardConfigFormTab(.essentials, [
                    entity(required: false),
                    content("label", default: nil),
                    content("content", default: "state"),
                    time,
                ].compactMap { $0 }),
                DashboardConfigFormTab(.appearance, [
                    section("icon_color", icon: "mdi:palette", expanded: true, [
                        grid(icon(), color(default: "state", state: true)),
                    ]),
                    section("more", icon: "mdi:dots-horizontal", expanded: true, [
                        flag("show_icon"),
                        flag("show_entity_picture", visible: when("show_icon", isNot: false)),
                    ]),
                ]),
                DashboardConfigFormTab(.extras, [interactions(tap: "more-info")]),
            ]
        )
    }

    private static func alertBadge(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let shown = [("name", true), ("state", false), ("icon", true)].filter { name, isShown in
            source["show_\(name)"]?.boolValue ?? isShown
        }
        return DashboardConfigForm(
            source,
            words: "badge.alert",
            show: ["displayed_elements": .array(shown.map { .string($0.0) })],
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: DashboardCardStubs.alertDomains),
                section("alert", icon: "mdi:alert-circle-outline", [
                    grid(
                        color("clear_color", default: "none", state: true, none: true),
                        color("alert_color", default: "state", state: true, none: true)
                    ),
                    flag("pulse"),
                ]),
                section("content", icon: "mdi:text-short", [
                    entityName(),
                    icon(),
                    select("displayed_elements", .list, ["name", "state", "icon"], multiple: true),
                ]),
                interactions(tap: "more-info"),
            ])],
            finish: { config, data, changed in
                config["displayed_elements"] = nil
                guard changed.contains("displayed_elements") else {
                    return
                }
                let shown = data["displayed_elements"]?.stringArrayValue ?? []
                for name in ["name", "state", "icon"] {
                    config["show_\(name)"] = .bool(shown.contains(name))
                }
            }
        )
    }

    private static func shortcutBadge(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let actions = ["navigate", "url", "assist", "perform-action", "none"]
        return DashboardConfigForm(
            source,
            words: "badge.shortcut",
            defaults: ["color": "primary"],
            tabs: [DashboardConfigFormTab(.config, [
                action("tap_action", default: "none", actions: actions),
                section("content", icon: "mdi:text-short", expanded: true, [
                    text("text"),
                    grid(icon(entity: nil, placeholder: "mdi:link"), color(default: "primary")),
                ]),
                section("additional_interactions", icon: "mdi:gesture-tap", [
                    action("hold_action", default: "none", actions: actions),
                    action("double_tap_action", default: "none", actions: actions),
                ]),
            ])]
        )
    }
}
