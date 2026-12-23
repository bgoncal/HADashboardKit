import HADashboardKit
import HAKit

@MainActor
extension DashboardConfigForms {
    static func mapCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let located = source.context.states.all.filter(hasLocation).map(\.entityId).sorted()
        let sources = Set(source.context.states.all
            .filter { $0.domain == Domain.geoLocation.rawValue }
            .compactMap { DashboardEntityAttributes($0).string("source") })
        let written = source["geo_location_sources"]?.arrayValue ?? []
        let original = source["map_style"]
        // A style of one's own is made on one of the frontend's: that one is picked, its rest kept.
        let style = original?.objectValue?["base"] ?? original.flatMap { $0.stringValue.map(HADashboardValue.string) }
        return DashboardConfigForm(
            source,
            words: "card.map",
            show: [
                "map_style": style ?? "default",
                "geo_location_sources": .array(written.compactMap(sourceName).map(HADashboardValue.string)),
            ],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                section("appearance", icon: "mdi:palette", [grid(
                    text("aspect_ratio"),
                    number("default_zoom", min: 0, default: 14),
                    select("theme_mode", .dropdown, ["auto", "light", "dark"]),
                    select("map_style", .dropdown, [
                        "default", "colorful", "gray", "muted", "natural", "neon", "toner",
                    ]),
                    number("hours_to_show", min: 0, default: 0),
                    flag("scale_ruler"),
                    flag("auto_fit"),
                    flag("fit_zones"),
                    flag("show_zone_radius"),
                    flag("cluster", default: true)
                )]),
                flag("show_all"),
                rows(
                    "entities", .mapEntity,
                    picker: ["entity": ["include_entities": .array(located.map(HADashboardValue.string))]],
                    label: "card.generic.entities"
                ),
                field("geo_location_sources", ["select": [
                    "mode": "dropdown", "multiple": true, "custom_value": true, "sort": true,
                    "options": .array(sources.sorted().map(HADashboardValue.string)),
                ]], label: "card.map.geo_location_sources"),
                field(
                    "conditions", ["ui_condition": ["filter": true]], label: "card.map.conditions",
                    helper: "card.map.conditions_helper"
                ),
            ])],
            finish: { config, data, changed in
                if changed.contains("map_style"), case var .object(style)? = original {
                    style["base"] = data["map_style"]
                    config["map_style"] = .object(style)
                }
                if changed.contains("geo_location_sources") {
                    let names = data["geo_location_sources"]?.stringArrayValue ?? []
                    config["geo_location_sources"] = .array(names.map { name in
                        written.first { sourceName($0) == name } ?? .string(name)
                    })
                    dropEmpty("geo_location_sources", in: &config)
                }
                if changed.contains("conditions") {
                    dropEmpty("conditions", in: &config)
                }
                if data["show_all"] == true, !changed.isDisjoint(with: ["show_all", "entities"]) {
                    dropEmpty("entities", in: &config)
                }
            }
        )
    }

    static func mapEntity(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let isZone = source.domain == .zone
        let modes = ["name", "state", "attribute", "icon"].map { mode -> HADashboardValue in
            ["value": .string(mode), "label": .string(source.words.text("card.map.label_modes.\(mode)"))]
        }
        return DashboardConfigForm(
            source,
            words: "card.generic",
            defaults: ["focus": true],
            tabs: [DashboardConfigFormTab(.config, [
                entity(),
                text("name"),
                color().setting("disabled", to: isZone ? true : nil),
                grid(
                    field(
                        "label_mode",
                        ["select": ["mode": "dropdown", "options": .array(modes)]],
                        disabled: isZone
                    ),
                    field(
                        "attribute",
                        ["attribute": ["hide_attributes": ["entity_picture", "friendly_name", "icon"]]],
                        disabled: isZone,
                        context: ["filter_entity": "entity"]
                    ),
                    text("unit").setting("disabled", to: isZone ? true : nil),
                    flag("focus", label: "card.map.focus", helper: "card.map.focus_helper")
                ),
            ])],
            finish: { config, data, changed in
                if changed.contains("entity"),
                   DashboardConfigFormSource.domain(of: data["entity"]?.stringValue) == .zone {
                    for key in ["color", "label_mode", "attribute", "unit"] {
                        config[key] = nil
                    }
                }
            }
        )
    }

    private static func hasLocation(_ entity: HAEntity) -> Bool {
        let attributes = DashboardEntityAttributes(entity)
        return attributes.number("latitude") != nil && attributes.number("longitude") != nil
    }

    private nonisolated static func sourceName(_ source: HADashboardValue) -> String? {
        source["source"]?.stringValue ?? source.stringValue
    }
}
