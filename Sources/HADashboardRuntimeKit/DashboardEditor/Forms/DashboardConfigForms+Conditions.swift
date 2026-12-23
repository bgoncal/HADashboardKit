import HADashboardKit

/// The conditions of a visibility (`ha-card-condition-*`), and those that pick a map's entities.
@MainActor
extension DashboardConfigForms {
    /// What the editor around a condition says of it: that it picks entities, and names none itself.
    nonisolated static let filterKey = DashboardConditionConversion.filterKey

    static func condition(
        _ source: DashboardConfigFormSource
    ) -> Result<DashboardConfigForm, DashboardConfigFormProblem> {
        let type = DashboardConditionType(.object(source.config))
        let isFilter = source.surroundings[filterKey]?.boolValue == true
        guard !isFilter || DashboardConditionConversion.canFilter(.object(source.config)) else {
            return noEditor(source)
        }
        let form: DashboardConfigForm
        switch type {
        case .state where isFilter: form = filterState(source)
        case .numericState where isFilter: form = filterNumericState(source)
        case .state, .numericState, .template, .sun, .zone:
            form = automationCondition(source)
        case .and, .or, .not: form = container(source, base: source.config)
        case .location:
            if source.has("locations"), source.has("target") || source.has("match_mode") {
                return .failure(DashboardConfigFormProblem(.locationsCombined))
            }
            form = location(source)
        case .screen:
            guard let sizes = DashboardScreenSize.sizes(of: source.string("media_query") ?? "") else {
                return .failure(DashboardConfigFormProblem(.unknownMediaQuery))
            }
            form = screen(source, sizes: sizes)
        case .time: form = time(source)
        case .user: form = user(source)
        case .viewColumns: form = viewColumns(source)
        case .device, .unknown: return noEditor(source)
        }
        return form.problem.map { .failure($0) } ?? .success(form)
    }

    private static func noEditor(
        _ source: DashboardConfigFormSource
    ) -> Result<DashboardConfigForm, DashboardConfigFormProblem> {
        .failure(DashboardConfigFormProblem(.noEditor(type: source.string("condition") ?? "state")))
    }

    // MARK: The automations' editors

    /// The conditions an automation has too, in its words, with its editor's fields.
    private static func automationCondition(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let entityId = source.surroundings["entity"]?.stringValue
        let base = DashboardConditionConversion.core(source.config, entityId: entityId)
        guard DashboardConditionType(.object(base)) != .not else {
            return container(source, base: base)
        }
        let element = AutomationElement(kind: .condition, value: .object(base))
        return DashboardConfigForm(
            source,
            words: "condition-editor.condition.\(element.typeKey)",
            base: base,
            show: AutomationDuration.formData(base),
            tabs: [DashboardConfigFormTab(.config, fields: AutomationElementForm.fields(for: element))]
        )
    }

    private static func container(
        _ source: DashboardConfigFormSource,
        base: [String: HADashboardValue]
    ) -> DashboardConfigForm {
        let isFilter = source.surroundings[filterKey]?.boolValue == true
        var base = base
        // One condition alone is a list of one.
        if let only = base["conditions"], only.objectValue != nil {
            base["conditions"] = [only]
        }
        return DashboardConfigForm(
            source,
            words: "condition-editor.condition.\(base["condition"]?.stringValue ?? "and")",
            base: base,
            tabs: [DashboardConfigFormTab(.config, [
                field("conditions", ["ui_condition": isFilter ? ["filter": true] : [:]], label: ""),
            ])],
            finish: { config, _, changed in
                if changed.contains("conditions"), config["conditions"] == nil {
                    config["conditions"] = []
                }
            }
        )
    }

    // MARK: Without an entity

    private static func filterState(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let isInverted = source.has("state_not")
        return DashboardConfigForm(
            source,
            words: "condition-editor.condition.state",
            show: [
                "invert": isInverted ? "true" : "false",
                "state": source["state_not"] ?? source["state"] ?? .null,
            ],
            tabs: [DashboardConfigFormTab(.config, [
                field("attribute", ["text": [:]]),
                grid(
                    select("invert", .dropdown, ["false", "true"], required: true),
                    field("state", ["text": ["multiple": .bool((source["state_not"] ?? source["state"])?
                            .arrayValue != nil)]])
                ),
            ])],
            finish: { config, data, _ in
                config["condition"] = "state"
                config["invert"] = nil
                config["state"] = nil
                config["state_not"] = nil
                config[data["invert"] == "true" ? "state_not" : "state"] = data["state"] ?? ""
                dropEmpty("attribute", in: &config)
            }
        )
    }

    private static func filterNumericState(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "condition-editor.condition.numeric_state",
            tabs: [DashboardConfigFormTab(.config, [
                field("attribute", ["text": [:]]),
                grid(number("above", step: nil), number("below", step: nil)),
            ])],
            finish: { config, _, _ in dropEmpty("attribute", in: &config) }
        )
    }

    // MARK: The dashboard's own

    private static func location(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let states = source.context.states.all
        let zones = states.filter { $0.domain == "zone" }.sorted { $0.entityId < $1.entityId }
        let base = DashboardConditionConversion.location(
            source.config,
            zones: zones.map { (id: $0.entityId, name: $0.attributes["friendly_name"] as? String ?? "") },
            taken: Set(zones.map(\.entityId)).union(source.context.hass.entityIds)
        )
        var fields: Schema = []
        if source.has("locations") {
            fields.append(info("condition-editor.condition.location.migrated"))
        }
        fields += [
            field("target", ["target": ["entity": ["domain": "zone"]]]),
            select("match_mode", .list, ["any_zone", "active_zone"], required: true),
            flag("away"),
        ]
        let named = Set(base["target"]?["entity_id"]?.stringArrayValue ?? [])
        let passive = zones.filter { named.contains($0.entityId) && $0.attributes["passive"] as? Bool == true }
        if base["match_mode"] == "active_zone", !passive.isEmpty {
            fields.append(field("passive_zones", own(.info, [
                "alert": "warning",
                "text": .string(source.words.text("condition-editor.condition.location.passive_zones", [
                    "count": String(passive.count),
                    "zones": passive.map { source.context.entityName($0.entityId) }.formatted(),
                ])),
            ])))
        }
        return DashboardConfigForm(
            source,
            words: "condition-editor.condition.location",
            base: base,
            defaults: ["match_mode": "any_zone"],
            tabs: [DashboardConfigFormTab(.config, fields)],
            finish: { config, _, _ in
                config["target"] = config["target"] ?? [:]
                if config["match_mode"] != "active_zone" {
                    config["match_mode"] = nil
                }
                if config["away"]?.boolValue != true {
                    config["away"] = nil
                }
            }
        )
    }

    private static func screen(
        _ source: DashboardConfigFormSource,
        sizes: Set<DashboardScreenSize>
    ) -> DashboardConfigForm {
        let prefix = "condition-editor.condition.screen"
        let options = DashboardScreenSize.allCases.map { size -> HADashboardValue in
            var label = source.words.text("\(prefix).breakpoints_list.\(size.rawValue)")
            if size.minimumWidth > 0 {
                label += " (\(source.words.text("\(prefix).min", ["size": String(size.minimumWidth)])))"
            }
            return ["value": .string(size.rawValue), "label": .string(label)]
        }
        let shown = DashboardScreenSize.allCases.filter(sizes.contains).map { HADashboardValue.string($0.rawValue) }
        return DashboardConfigForm(
            source,
            words: prefix,
            show: ["breakpoints": .array(shown)],
            tabs: [DashboardConfigFormTab(.config, [
                field("breakpoints", ["select": [
                    "mode": "list", "multiple": true, "options": .array(options),
                ]]),
            ])],
            finish: { config, data, changed in
                config["breakpoints"] = nil
                if changed.contains("breakpoints") {
                    let picked = (data["breakpoints"]?.stringArrayValue ?? [])
                        .compactMap(DashboardScreenSize.init(rawValue:))
                    config["media_query"] = .string(DashboardScreenSize.mediaQuery(for: Set(picked)))
                }
            }
        )
    }

    private static func time(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "condition-editor.condition.time",
            tabs: [DashboardConfigFormTab(.config, [
                field("after", ["time": ["no_second": true]]),
                field("before", ["time": ["no_second": true]]),
                select(
                    "weekdays", .list, ["mon", "tue", "wed", "thu", "fri", "sat", "sun"],
                    multiple: true
                ),
            ])],
            finish: { config, _, _ in
                for key in ["after", "before", "weekdays"] {
                    dropEmpty(key, in: &config)
                }
            }
        )
    }

    private static func user(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "condition-editor.condition.user",
            tabs: [DashboardConfigFormTab(.config, [
                field("users", own(.users), label: "condition-editor.condition.user.label"),
            ])],
            finish: { config, _, _ in config["users"] = config["users"] ?? [] }
        )
    }

    private static func viewColumns(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let unit = source.words.text("condition-editor.condition.view_columns.unit")
        return DashboardConfigForm(
            source,
            words: "condition-editor.condition.view_columns",
            tabs: [DashboardConfigFormTab(.config, [
                grid(number("min", min: 1, unit: unit), number("max", min: 1, unit: unit)),
            ])]
        )
    }
}
