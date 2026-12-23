import HADashboardKit

/// What an automatic section is filled with (`hui-device-section-strategy-editor`,
/// `hui-entities-section-strategy-editor`, `hui-common-controls-section-strategy-editor`).
@MainActor
extension DashboardConfigForms {
    static func sectionStrategy(
        _ type: DashboardSectionStrategyType,
        _ source: DashboardConfigFormSource
    ) -> DashboardConfigForm? {
        switch type {
        case .commonControls: commonControlsStrategy(source)
        case .device: deviceStrategy(source)
        case .entities: entitiesStrategy(source)
        // One somebody else wrote has only YAML.
        case .unknown: nil
        }
    }

    private static func deviceStrategy(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let hass = source.context.hass
        let deviceId = source.string("device_id")
        let entities = hass.entityIds.filter { id in
            guard let entry = hass.entities[id], let deviceId else {
                return false
            }
            return entry.deviceId == deviceId && !entry.isHidden
        }
        let categories: [HADashboardValue] = DashboardSectionCategory.offered.map { category in
            [
                "value": .string(category.rawValue),
                "label": .string(
                    source.words.text("ui.panel.lovelace.strategy.device.categories.\(category.rawValue)")
                ),
            ]
        }
        return DashboardConfigForm(
            source,
            words: "strategy.device",
            defaults: [
                "categories": .array(DashboardSectionCategory.standard.map { .string($0.rawValue) }),
                "display": "tiles",
                "heading": .string(DashboardSectionHeading.device.rawValue),
            ],
            tabs: [DashboardConfigFormTab(.config, [
                field("device_id", ["device": [:]], required: true),
                select("heading", .dropdown, DashboardSectionHeading.offered.map(\.rawValue)),
                field("categories", [
                    "select": ["mode": "list", "multiple": true, "options": .array(categories)],
                ]),
                select("display", .box, ["tiles", "list"]),
                flag("group_by_category"),
                entities.isEmpty ? nil : section("entities", icon: "mdi:format-list-bulleted", [
                    field("exclude_entities", ["entity": [
                        "multiple": true, "include_entities": HADashboardValue(entities),
                    ]]),
                ]),
            ].compactMap { $0 })],
            finish: { config, _, changed in
                if changed.contains("device_id") {
                    // They were the other device's.
                    config["exclude_entities"] = nil
                }
            }
        )
    }

    private static func entitiesStrategy(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let types = (source["entity_types"]?.stringArrayValue ?? []).map(DashboardEntityType.init(key:))
        var target: [String: HADashboardValue] = [
            "primary_entities_only": .bool(!source.flag("include_config_and_diagnostic")),
        ]
        if !types.isEmpty {
            target["entity"] = .array(types.map { type in
                var filter: [String: HADashboardValue] = ["domain": .string(type.domain)]
                if let deviceClass = type.deviceClass, deviceClass != DashboardEntityType.noDeviceClass {
                    filter["device_class"] = .string(deviceClass)
                }
                return .object(filter)
            })
        }
        return DashboardConfigForm(
            source,
            words: "strategy.entities",
            defaults: ["group_by": .string(DashboardSectionGrouping.none.rawValue)],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                field("entity_types", own(.entityTypes)),
                flag("include_config_and_diagnostic"),
                field("target", ["target": .object(target)], required: true),
                field("name", ["entity_name": ["allow_custom": false]]),
                select("group_by", .dropdown, DashboardSectionGrouping.offered.map(\.rawValue), required: true),
            ])],
            finish: { config, data, changed in
                if changed.contains("group_by"), data["group_by"]?.stringValue == "none" {
                    config["group_by"] = nil
                }
                if changed.contains("entity_types"), data["entity_types"]?.arrayValue?.isEmpty ?? true {
                    config["entity_types"] = nil
                }
            }
        )
    }

    private static func commonControlsStrategy(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "strategy.common_controls",
            tabs: [DashboardConfigFormTab(.config, [
                number("limit", min: 1),
                flag("hide_empty"),
                section("entities", icon: "mdi:format-list-bulleted", [
                    entity("include_entities", required: false, multiple: true),
                    field("exclude_entities", ["entity": ["multiple": true]]),
                ]),
            ])]
        )
    }
}
