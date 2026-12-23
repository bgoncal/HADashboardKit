import Foundation
import HADashboardKit

/// The cards about one entity that is pressed, lit, warmed or read.
@MainActor
extension DashboardConfigForms {
    static func buttonCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        var shown: [String: HADashboardValue] = [:]
        if let height = source.string("icon_height"), height.contains("px") {
            let digits = height.prefix { $0.isNumber || $0 == "." }
            shown["icon_height"] = .string(String(digits))
        }
        return DashboardConfigForm(
            source,
            words: "card.button",
            base: DashboardConfigMigrations.stateColor(source.config, isDefault: true),
            defaults: ["show_name": true, "show_icon": true],
            show: shown,
            tabs: [DashboardConfigFormTab(.config, [
                entity(required: false),
                entityName(),
                grid(
                    icon(),
                    text("icon_height", suffix: "px"),
                    color(default: "state", state: true, none: true),
                    theme()
                ),
                grid(flag("show_name"), flag("show_state"), flag("show_icon")),
                interactions(
                    tap: source.domain?.togglesOnTap == true ? "toggle" : "more-info",
                    hold: "more-info",
                    holdIsOptional: false
                ),
            ])],
            finish: { config, _, changed in
                guard changed.contains("icon_height") else {
                    return
                }
                dropEmpty("icon_height", in: &config)
                if let height = config["icon_height"]?.stringValue, !height.hasSuffix("px") {
                    config["icon_height"] = .string(height + "px")
                }
            }
        )
    }

    static func lightCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.light", [
            entity(domains: ["light"]),
            entityName(),
            grid(icon()),
            theme(),
            interactions(tap: "toggle", hold: "more-info", holdIsOptional: false),
        ])
    }

    static func thermostatCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let isWaterHeater = source.domain == .waterHeater
        return dialCard(
            source,
            domains: ["climate", "water_heater"],
            showsCurrent: !isWaterHeater,
            features: isWaterHeater
                ? [.waterHeaterOperationModes]
                : [.climateHvacModes, .climatePresetModes, .climateFanModes, .climateSwingModes,
                   .climateSwingHorizontalModes]
        )
    }

    static func humidifierCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        dialCard(
            source,
            domains: ["humidifier"],
            showsCurrent: true,
            features: [.humidifierModes, .humidifierToggle]
        )
    }

    private static func dialCard(
        _ source: DashboardConfigFormSource,
        domains: [String],
        showsCurrent: Bool,
        features types: [DashboardCardFeatureType]
    ) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.\(source.string("type") ?? "")",
            show: emptyFeatures(source),
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: domains),
                entityName(),
                grid(theme()),
                showsCurrent ? flag("show_current_as_primary") : nil,
                section("features", icon: "mdi:list-box", label: "card.generic.features", [
                    features(types: types.map(\.rawValue)),
                ]),
            ].compactMap { $0 })],
            finish: { config, _, changed in finishFeatures(&config, changed: changed) }
        )
    }

    static func sensorCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.sensor",
            defaults: ["graph": "none"],
            show: ["detail": .bool(source["detail"]?.intValue == 2)],
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: ["counter", "input_number", "number", "sensor"], required: false),
                entityName(),
                grid(
                    icon(),
                    color(state: true),
                    select("graph", .list, ["none", "line"]),
                    text("unit"),
                    flag("detail"),
                    theme(),
                    hoursToShow()
                ),
                group("limits", number("min", step: nil), number("max", step: nil)),
            ])],
            finish: finishDetail
        )
    }
}
