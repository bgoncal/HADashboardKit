import HADashboardKit

/// The heading card and the badges beside it.
@MainActor
extension DashboardConfigForms {
    static func headingCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.heading",
            base: DashboardConfigMigrations.heading(source.config),
            defaults: ["heading_style": "title"],
            tabs: [DashboardConfigFormTab(.config, [
                select("heading_style", .list, ["title", "subtitle"]),
                text("heading"),
                icon(entity: nil),
                interactions([action("tap_action", default: "none", actions: plainActions)]),
                section("badges", icon: "mdi:list-box", label: "card.heading.badges", [
                    rows("badges", .headingBadge, label: "card.heading.badges"),
                ]),
            ])]
        )
    }

    static func entityHeadingBadge(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.heading.entity_config",
            base: DashboardConfigMigrations.headingBadge(source.config),
            defaults: ["type": "entity", "show_icon": true],
            tabs: [DashboardConfigFormTab(.config, [
                entity(required: false),
                content("content", default: "state"),
                section("icon_color", icon: "mdi:palette", [
                    grid(icon(), color(default: "none", state: true, none: true)),
                    flag("show_icon"),
                ]),
                interactions(tap: "none"),
                visibility,
            ])],
            finish: finishVisibility
        )
    }

    static func buttonHeadingBadge(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.heading.button_config",
            tabs: [DashboardConfigFormTab(.config, [
                text("text"),
                grid(icon(entity: nil), color()),
                interactions(tap: "none", actions: ["navigate", "url", "perform-action", "assist", "none"]),
                visibility,
            ])],
            finish: finishVisibility
        )
    }

    private static let visibility = section(
        "visibility", icon: "mdi:eye", label: "card.heading.entity_config.visibility",
        [
            info("card.heading.entity_config.visibility_explanation"),
            field("visibility", ["ui_condition": [:]], context: ["entity": "entity"], label: ""),
        ]
    )

    private static let finishVisibility: DashboardConfigForm.Finish = { config, _, changed in
        if changed.contains("visibility") {
            dropEmpty("visibility", in: &config)
        }
    }
}
