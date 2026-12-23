import HADashboardKit

@MainActor
extension DashboardConfigForms {
    static func tileCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let base = DashboardConfigMigrations.tile(source.config)
        let state = source.domain.map { DashboardEntityPresenter.defaultStateParts(forDomain: $0.rawValue) } ?? []
        let lines = [parts(base["primary"]), parts(base["secondary"], default: state)]
        let time = timeFormat(entityId: source.entityId, entity: source.entity, lines: lines)
        return DashboardConfigForm(
            source,
            words: "card.tile",
            base: base,
            defaults: ["features_position": "bottom"],
            show: [
                "vertical": .null,
                "content_layout": source.flag("vertical") ? "vertical" : "horizontal",
            ].merging(emptyFeatures(source)) { $1 },
            tabs: [
                DashboardConfigFormTab(.essentials, [
                    entity(required: false),
                    content("primary", default: "name"),
                    content("secondary", default: "state"),
                    time,
                    features(),
                ].compactMap { $0 }),
                DashboardConfigFormTab(.appearance, [
                    section("icon_color", icon: "mdi:palette", expanded: true, [
                        grid(icon(), color(default: "state", state: true)),
                    ]),
                    section("structure", icon: "mdi:page-layout-body", expanded: true, [
                        contentLayout(),
                        select(
                            "features_position", .box, ["bottom", "inline"], required: true,
                            visible: all(when(exists: "features"), when("content_layout", isNot: "vertical"))
                        ),
                    ]),
                    section("more", icon: "mdi:dots-horizontal", expanded: true, [flag("show_entity_picture")]),
                ]),
                DashboardConfigFormTab(.extras, [interactions([
                    action("tap_action", default: "more-info"),
                    action("icon_tap_action", default: iconTap(source.domain)),
                    optionalActions([
                        action("hold_action", default: "none"),
                        action("icon_hold_action", default: "none"),
                        action("double_tap_action", default: "none"),
                        action("icon_double_tap_action", default: "none"),
                    ]),
                ])]),
            ],
            finish: { config, data, changed in
                finishContentLayout(&config, data: data, changed: changed)
                finishFeatures(&config, changed: changed)
            }
        )
    }

    /// What touching a tile's icon does when nothing says so: `getEntityDefaultTileIconAction`.
    private static func iconTap(_ domain: Domain?) -> String {
        guard let domain else {
            return "more-info"
        }
        return domain.togglesOnTap || domain.tileIconPresses ? "toggle" : "none"
    }

    /// No features is what a card without any is shown with: a field that asks whether there are
    /// some must not find an empty list.
    static func emptyFeatures(_ source: DashboardConfigFormSource) -> [String: HADashboardValue] {
        source["features"]?.arrayValue?.isEmpty == true ? ["features": .null] : [:]
    }
}

extension DashboardConfigForms {
    static func content(_ name: String, default defaultContent: String?) -> HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        options["default_content"] = defaultContent.map(HADashboardValue.string)
        return field(name, ["ui_entity_content": .object(options)], context: ["entity": "entity"])
    }

    static func finishFeatures(_ config: inout [String: HADashboardValue], changed: Set<String>) {
        if changed.contains("features") {
            dropEmpty("features", in: &config)
        }
    }

    static func all(_ conditions: HADashboardValue...) -> HADashboardValue {
        ["condition": "and", "conditions": .array(conditions)]
    }

    static func interactions(_ actions: Schema) -> HADashboardValue {
        section("interactions", icon: "mdi:gesture-tap", actions)
    }
}
