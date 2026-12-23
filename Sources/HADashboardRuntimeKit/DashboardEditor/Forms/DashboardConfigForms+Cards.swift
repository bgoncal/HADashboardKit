import HADashboardKit
import HAKit

/// The cards that show one thing, and those with little to ask.
@MainActor
extension DashboardConfigForms {
    static func alarmPanelCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let order = AlarmMode.allCases.filter { $0 != .disarmed }
        let states = order.map { "arm_" + $0.rawValue.replacingOccurrences(of: "armed_", with: "") }
        let supported = source.entity.map {
            Set(AlarmMode.supported(by: DashboardEntityAttributes($0).supportedFeatures, in: order)
                .map { "arm_" + $0.rawValue.replacingOccurrences(of: "armed_", with: "") })
        } ?? Set(states)
        return DashboardConfigForm(
            source,
            words: "card.alarm-panel",
            defaults: ["states": .array(states.filter(supported.contains).map(HADashboardValue.string))],
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: ["alarm_control_panel"]),
                entityName(),
                theme(),
                select(
                    "states", .list, states, multiple: true,
                    disabledOptions: Set(states).subtracting(supported)
                ),
            ])],
            finish: { config, _, changed in
                if changed.contains("states"), let picked = config["states"]?.stringArrayValue {
                    // The buttons are drawn in the order of the list: always the same one.
                    config["states"] = .array(
                        (states.filter(picked.contains) + picked.filter { !states.contains($0) })
                            .map(HADashboardValue.string)
                    )
                }
            }
        )
    }

    static func alertCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.alert",
            show: ["content_layout": source.flag("vertical") ? "vertical" : "horizontal"],
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: ["alarm_control_panel", "binary_sensor", "cover", "lock"]),
                section("alert", icon: "mdi:alert-circle-outline", [
                    grid(
                        color("clear_color", default: "none", state: true, none: true),
                        color("alert_color", default: "state", state: true, none: true)
                    ),
                    flag("pulse"),
                ]),
                section("content", icon: "mdi:text-short", [
                    entityName(),
                    grid(icon(), flag("hide_state")),
                    contentLayout(),
                ]),
                interactions(tap: "more-info"),
            ])],
            finish: { config, data, changed in
                finishContentLayout(&config, data: data, changed: changed)
                if changed.contains("hide_state"), data["hide_state"] == true {
                    config["state_content"] = nil
                }
            }
        )
    }

    static func areaCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let base = DashboardConfigMigrations.area(source.config)
        let display = base["display_type"]?.stringValue ?? "picture"
        let isCompact = display == "compact"
        let isCamera = display == "camera"
        var shown = emptyFeatures(source)
        shown["vertical"] = .null
        shown["content_layout"] = isCompact ? (source.flag("vertical") ? "vertical" : "horizontal") : .null
        return DashboardConfigForm(
            source,
            words: "card.area",
            base: base,
            defaults: [
                "display_type": "picture", "features_position": "bottom", "camera_view": "auto",
                "alert_classes": ["motion", "moisture"], "sensor_classes": ["temperature", "humidity"],
            ],
            show: shown,
            tabs: [
                DashboardConfigFormTab(.essentials, [
                    field("area", ["area": [:]], required: true),
                    text("name"),
                    deviceClasses("alert_classes", .binarySensor, source),
                    deviceClasses("sensor_classes", .sensor, source),
                    features(context: ["area_id": "area", "exclude_entities": "exclude_entities"]),
                ]),
                DashboardConfigFormTab(.appearance, [
                    section("display", icon: "mdi:palette", expanded: true, [
                        select(
                            "display_type", .dropdown, ["compact", "icon", "picture", "camera"], required: true
                        ),
                        select(
                            "camera_view", .dropdown, ["auto", "live"], visible: when("display_type", is: "camera")
                        ),
                        color(),
                    ]),
                    section(
                        "structure", icon: "mdi:page-layout-body", expanded: true,
                        visible: any(when("display_type", is: "compact"), when(exists: "features")),
                        [
                            contentLayout(.dropdown, visible: when("display_type", is: "compact")),
                            select(
                                "features_position", .box, ["bottom", "inline"], required: true,
                                visible: all(
                                    when(exists: "features"), when("content_layout", isNot: "vertical")
                                )
                            ),
                        ]
                    ),
                ]),
                DashboardConfigFormTab(.extras, [interactions([
                    action("tap_action", default: "none", actions: plainActions),
                    isCompact ? nil : action(
                        "image_tap_action",
                        default: isCamera ? "more-info" : "none",
                        actions: (isCamera ? ["more-info"] : []) + plainActions
                    ),
                ].compactMap { $0 })]),
            ],
            finish: { config, data, changed in
                finishContentLayout(&config, data: data, changed: changed)
                finishFeatures(&config, changed: changed)
                guard changed.contains("display_type") else {
                    return
                }
                let display = data["display_type"]
                if display != "camera" {
                    config["camera_view"] = nil
                }
                if display != "compact" {
                    config["vertical"] = nil
                }
                let opensCamera = config["image_tap_action"]?["action"] == "more-info"
                if display == "compact" || (display != "camera" && opensCamera) {
                    config["image_tap_action"] = nil
                }
            }
        )
    }

    /// The device classes the entities of the area have, beside the ones already picked.
    private static func deviceClasses(
        _ name: String,
        _ domain: Domain,
        _ source: DashboardConfigFormSource
    ) -> HADashboardValue {
        let house = source.context.hass
        let areaId = source.string("area")
        let present = source.context.states.all
            .filter { $0.domain == domain.rawValue && areaId != nil }
            .filter { house.context(of: $0.entityId).area?.areaId == areaId }
            .compactMap { DashboardEntityAttributes($0).string("device_class") }
        let chosen = source[name]?.stringArrayValue ?? (domain == .sensor
            ? ["temperature", "humidity"]
            : ["motion", "moisture"])
        let classes = Set(present).union(chosen).sorted()
        let presenter = source.context.presenter
        return field(name, ["select": [
            "mode": "dropdown", "multiple": true, "reorder": true, "custom_value": true,
            "options": .array(classes.map { deviceClass -> HADashboardValue in
                [
                    "value": .string(deviceClass),
                    "label": .string(presenter.deviceClassName(deviceClass, domain: domain)),
                ]
            }),
        ]])
    }

    static func emptyStateCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.empty_state",
            show: ["style": source.flag("content_only") ? "content-only" : "card"],
            tabs: [DashboardConfigFormTab(.config, [
                select("style", .box, ["card", "content-only"], required: true),
                icon(entity: nil),
                color("icon_color"),
                text("title"),
                text("content", multiline: true),
                field("buttons", ["object": [
                    "multiple": true,
                    "label_field": "text",
                    "translation_key": "buttons",
                    "field_order": ["text", "icon", "appearance", "variant", "tap_action"],
                    "fields": [
                        "text": ["required": true, "selector": ["text": [:]]],
                        "icon": ["selector": ["icon": [:]]],
                        "appearance": ["selector": ["select": [
                            "mode": "dropdown", "translation_key": "appearance",
                            "options": ["accent", "filled", "outlined", "plain"],
                        ]]],
                        "variant": ["selector": ["select": [
                            "mode": "dropdown", "translation_key": "variant",
                            "options": ["brand", "neutral", "success", "warning", "danger"],
                        ]]],
                        "tap_action": ["required": true, "selector": ["ui_action": ["default_action": "none"]]],
                    ],
                ]]),
            ])],
            finish: { config, data, changed in
                finishFrameless(&config, data: data, changed: changed, flag: "content_only", style: "content-only")
            }
        )
    }

    static func markdownCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.markdown",
            show: ["style": source.flag("text_only") ? "text-only" : "card"],
            tabs: [DashboardConfigFormTab(.config, [
                select("style", .box, ["card", "text-only"], required: true),
                text("title", visible: when("style", isNot: "text-only")),
                field("content", ["template": [:]], required: true),
                interactions(tap: "none", actions: plainActions, before: [info("card.markdown.actions_warning")]),
            ])],
            finish: { config, data, changed in
                finishFrameless(&config, data: data, changed: changed, flag: "text_only", style: "text-only")
            }
        )
    }

    static func entityCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.entity", [
            entity(),
            entityName(),
            grid(
                icon(),
                field("attribute", ["attribute": [:]], context: ["filter_entity": "entity"]),
                text("unit"),
                theme(),
                flag("state_color")
            ),
            interactions(tap: "more-info", actions: entityActions),
        ])
    }

    static func glanceCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.glance",
            base: DashboardConfigMigrations.stateColor(source.config, isDefault: true),
            defaults: ["show_name": true, "show_icon": true, "show_state": true],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                grid(number("columns", min: 1), theme()),
                grid(flag("show_name"), flag("show_icon"), flag("show_state")),
                color(default: "state", state: true, none: true),
                rows("entities", .glanceEntity, label: "card.generic.entities"),
            ])]
        )
    }

    static func glanceEntity(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let state: [HADashboardEntityContentPart] = [.state(variant: source.flag("show_last_changed")
            ? "last_changed" : nil)]
        let time = timeFormat(entityId: source.entityId, entity: source.entity, lines: [state])
        return DashboardConfigForm(
            source,
            words: "card.generic",
            base: DashboardConfigMigrations.stateColor(DashboardConfigMigrations.timeFormat(source.config)),
            defaults: ["show_state": true],
            tabs: [DashboardConfigFormTab(.config, [
                entity(),
                entityName(),
                grid(icon(), color(state: true, none: true), flag("show_last_changed"), flag("show_state")),
                time,
                interactions(tap: "more-info"),
            ].compactMap { $0 })]
        )
    }

    static func iframeCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.iframe", [
            text("title"), grid(text("url", required: true), text("aspect_ratio")), flag("hide_background"),
        ])
    }

    static func mediaControlCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.media-control", [entity(domains: ["media_player"]), entityName(), theme()])
    }

    static func plantStatusCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.plant-status", [entity(domains: ["plant"]), entityName(), theme()])
    }

    static func shortcutCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let actions = ["navigate", "url", "assist", "perform-action", "none"]
        return DashboardConfigForm(
            source,
            words: "card.shortcut",
            defaults: ["color": "primary"],
            show: ["content_layout": source.flag("vertical") ? "vertical" : "horizontal", "vertical": .null],
            tabs: [DashboardConfigFormTab(.config, [
                action("tap_action", default: nil, actions: actions, required: true),
                section("content", icon: "mdi:text-short", expanded: true, [
                    grid(text("label"), text("description")),
                    grid(icon(entity: nil, placeholder: "mdi:link"), color(default: "primary")),
                    contentLayout(),
                ]),
                section("additional_interactions", icon: "mdi:gesture-tap", [
                    action("hold_action", default: "none", actions: actions),
                    action("double_tap_action", default: "none", actions: actions),
                ]),
            ])],
            finish: { config, data, changed in finishContentLayout(&config, data: data, changed: changed) }
        )
    }

    static func weatherCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let features = DashboardEntityAttributes(source.entity).supportedFeatures
        let types = WeatherForecastType.supported(by: features).map(\.rawValue)
        let shows = switch (source["show_current"]?.boolValue, source["show_forecast"]?.boolValue) {
        case (false, _): "show_forecast"
        case (_, false): "show_current"
        default: "show_both"
        }
        let hasForecast = !types.isEmpty || !(source.entity?.attributes["forecast"] as? [Any] ?? []).isEmpty
        return DashboardConfigForm(
            source,
            words: "card.weather-forecast",
            show: hasForecast ? ["forecast": .string(shows)] : [:],
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: ["weather"]),
                entityName(),
                flag("round_temperature"),
                grid(
                    field(
                        "secondary_info_attribute", ["attribute": [:]], context: ["filter_entity": "entity"]
                    ),
                    theme()
                ),
            ] + (types.isEmpty ? [] : [select("forecast_type", .dropdown, types)]) + (hasForecast ? [
                select("forecast", .dropdown, ["show_both", "show_current", "show_forecast"]),
                number("forecast_slots", min: 1, max: 72, default: 5),
            ] : []) + [
                interactions(tap: "more-info"),
            ])],
            finish: { config, data, changed in
                config["forecast"] = nil
                if changed.contains("forecast") {
                    config["show_current"] = data["forecast"] == "show_forecast" ? false : true
                    config["show_forecast"] = data["forecast"] == "show_current" ? false : true
                }
            }
        )
    }
}
