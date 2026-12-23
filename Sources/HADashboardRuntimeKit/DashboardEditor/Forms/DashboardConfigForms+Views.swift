import HADashboardKit

/// A view, and what is over and under its sections (`hui-view-editor`, `hui-view-background-editor`,
/// `hui-view-header-settings-editor`, `hui-view-footer-settings-editor`).
@MainActor
extension DashboardConfigForms {
    /// The settings only a view of sections has.
    private nonisolated static let sectionsKeys = ["max_columns", "dense_section_placement", "top_margin"]

    static func view(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let isSections = when("type", is: .string(HADashboardViewType.sections.rawValue))
        return DashboardConfigForm(
            source,
            words: "edit_view",
            defaults: ["max_columns": .number(Double(HADashboardView.defaultMaxColumns))],
            show: [
                "type": .string(DashboardViewSettings.typeName(of: .object(source.config))),
                "background": .object(DashboardViewSettings.background(source["background"])),
            ],
            tabs: [
                DashboardConfigFormTab(.settings, [
                    select(
                        "type",
                        .dropdown,
                        ["sections", "masonry", "sidebar", "panel"],
                        key: "types",
                        required: true
                    ),
                    text("title"),
                    icon(entity: nil),
                    flag("show_icon_and_title"),
                    field(
                        "path",
                        ["text": [:]],
                        label: "card.generic.url",
                        helper: "edit_view.path_helper"
                    ),
                    theme(),
                    flag("subview"),
                    section("section_specifics", icon: "mdi:view-grid-outline", expanded: true, visible: isSections, [
                        field("max_columns", own(.maxColumns)),
                        flag("dense_section_placement"),
                        flag("top_margin"),
                    ]),
                ]),
                DashboardConfigFormTab(.background, [background]),
            ],
            finish: { config, data, changed in
                for key in ["title", "icon", "path", "theme"] where changed.contains(key) {
                    if data[key]?.stringValue?.isEmpty ?? true {
                        config[key] = nil
                    }
                }
                for key in ["show_icon_and_title", "subview"] + sectionsKeys where changed.contains(key) {
                    if data[key] == false {
                        config[key] = nil
                    }
                }
                guard changed.contains("type") else {
                    return
                }
                // The old spelling of a panel view, which would still make it one.
                config["panel"] = nil
                if data["type"]?.stringValue != HADashboardViewType.sections.rawValue {
                    for key in sectionsKeys {
                        config[key] = nil
                    }
                }
            }
        )
    }

    private static var background: HADashboardValue {
        let alignments = [
            "top left", "top center", "top right", "center left", "center", "center right", "bottom left",
            "bottom center", "bottom right",
        ]
        return group(
            "background",
            field(
                "image",
                ["media": [
                    "accept": ["image/*"], "image_upload": true, "hide_content_type": true,
                    "content_id_helper": "card.picture.content_id_helper",
                ]],
                label: "edit_view.background.image"
            ),
            section(
                "settings",
                icon: "mdi:cog",
                expanded: true,
                label: "edit_view.background.settings",
                [
                    number(
                        "opacity", min: 0, max: 100, step: 10, slider: true, unit: "%",
                        label: "edit_view.background.opacity"
                    ),
                    field(
                        "attachment",
                        ["button_toggle": [
                            "translation_key": "background.attachment", "options": ["scroll", "fixed"],
                        ]],
                        label: "edit_view.background.attachment.name"
                    ),
                    backgroundChoice("size", ["auto", "cover", "contain"]),
                    backgroundChoice("alignment", alignments),
                    backgroundChoice("repeat", ["repeat", "no-repeat"]),
                ]
            )
        )
    }

    private static func backgroundChoice(_ name: String, _ options: [String]) -> HADashboardValue {
        select(
            name,
            .dropdown,
            options,
            key: "background.\(name)",
            required: true,
            label: "edit_view.background.\(name).name"
        )
    }

    static func viewHeader(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "edit_view_header.settings",
            defaults: ["layout": "center", "badges_position": "bottom", "badges_wrap": "wrap"],
            tabs: [DashboardConfigFormTab(.config, [
                select("layout", .box, ["responsive", "start", "center"]),
                select("badges_position", .box, ["bottom", "top"]),
                select("badges_wrap", .box, ["wrap", "scroll"]),
            ])]
        )
    }

    static func viewFooter(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "edit_view_footer.settings",
            defaults: ["max_width": .number(HADashboardViewFooter.defaultMaxWidth)],
            tabs: [DashboardConfigFormTab(.config, [
                number("max_width", min: 100, max: 1600, step: 10, slider: true, unit: "px"),
            ])]
        )
    }
}
