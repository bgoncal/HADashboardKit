import HADashboardKit
import HAKit

/// The cards that draw a history or a statistic.
@MainActor
extension DashboardConfigForms {
    static func historyGraphCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let hasTimeline = source.entityIds().contains { !isNumeric($0, in: source.context) }
        return DashboardConfigForm(
            source,
            words: "card.history-graph",
            defaults: ["show_names": true],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                grid(
                    number("hours_to_show", min: 0, step: nil, default: 24),
                    flag("show_names", default: true),
                    flag("logarithmic_scale"),
                    flag("expand_legend")
                ),
                hasTimeline
                    ? select(
                        "label_position", .dropdown, ["side", "below"],
                        visible: when("show_names", isNot: false)
                    )
                    : nil,
                grid(number("min_y_axis", step: nil), number("max_y_axis", step: nil)),
                fitYData,
                rows("entities", .historyEntity, label: "card.generic.entities"),
            ].compactMap { $0 })]
        )
    }

    static func historyEntity(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let isNumeric = source.entityId.map { isNumeric($0, in: source.context) } ?? true
        let form = DashboardConfigForm(
            source,
            words: "card.generic",
            tabs: [DashboardConfigFormTab(.config, [
                entity(),
                entityName(),
                color().setting("disabled", to: isNumeric ? nil : true),
            ])],
            finish: { config, data, changed in
                // The states of a timeline have colours of their own.
                let domain = DashboardConfigFormSource.domain(of: data["entity"]?.stringValue)
                if changed.contains("entity"), domain?.hasNumericState != true, domain != .sensor {
                    config["color"] = nil
                }
            }
        )
        return form
    }

    private static func isNumeric(_ entityId: String, in context: DashboardContext) -> Bool {
        if DashboardConfigFormSource.domain(of: entityId)?.hasNumericState == true {
            return true
        }
        let attributes = DashboardEntityAttributes(context.states.entity(entityId))
        return attributes.string("unit_of_measurement") != nil || attributes.string("state_class") != nil
    }

    static let fitYData = flag(
        "fit_y_data",
        visible: any(when(exists: "min_y_axis"), when(exists: "max_y_axis"))
    )

    static func statisticsGraphCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let usesDate = source.flag("energy_date_selection")
        let ids = source.entityIds()
        let known = ids.compactMap { source.statistics[$0] }
        // What none of the statistics keeps can not be drawn; nothing is known of an empty card.
        let supported = StatisticType.allCases.filter { type in
            known.isEmpty || known.contains { type.isKept(by: $0) }
        }
        let units = Set(known.compactMap(\.unit)).sorted()
        let periods = ["5minute", "hour", "day", "week", "month", "year"]
        let isExternal = ids.contains(where: DashboardStatisticMetadata.isExternal)
        return DashboardConfigForm(
            source,
            words: "card.statistics-graph",
            defaults: [
                "chart_type": "line",
                "period": usesDate ? "auto" : "hour",
                "stat_types": .array(supported.map { .string($0.rawValue) }),
            ],
            show: collectionKey(source).merging(bareStatType(source)) { $1 },
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                grid(
                    select("chart_type", .dropdown, ["line", "line-stack", "bar", "bar-stack"], required: true),
                    number(
                        "days_to_show", min: 1, default: 30, visible: when("energy_date_selection", isNot: true)
                    )
                ),
                select(
                    "period", .dropdown, (usesDate ? ["auto"] : []) + periods, required: true,
                    disabledOptions: isExternal ? ["5minute"] : []
                ),
                grid(
                    energyKey(visible: when("energy_date_selection", is: true)),
                    flag("energy_date_selection")
                ),
                select(
                    "stat_types", .list, StatisticType.allCases.map(\.rawValue), multiple: true,
                    disabledOptions: Set(StatisticType.allCases.filter { !supported.contains($0) }.map(\.rawValue))
                ),
                grid(
                    number("min_y_axis", step: nil),
                    number("max_y_axis", step: nil),
                    fitYData,
                    flag("logarithmic_scale"),
                    flag("hide_legend"),
                    flag("expand_legend", visible: when("hide_legend", isNot: true))
                ),
                units.count > 1
                    ? field("unit", ["select": [
                        "mode": "dropdown", "options": .array(units.map(HADashboardValue.string)),
                    ]])
                    : nil,
                rows(
                    "entities", .statisticEntity, picker: ["statistic": [:]],
                    label: "card.statistics-graph.picked_statistic"
                ),
            ].compactMap { $0 })],
            finish: finishCollectionKey
        )
    }

    /// One type may be written without a list.
    private static func bareStatType(_ source: DashboardConfigFormSource) -> [String: HADashboardValue] {
        guard case let .string(type)? = source["stat_types"] else {
            return [:]
        }
        return ["stat_types": [.string(type)]]
    }

    static func statisticEntity(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.generic", [
            field("entity", ["statistic": [:]], required: true),
            entityName(),
            color(),
        ])
    }

    static func statisticCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let types: [StatisticType] = [.mean, .min, .max, .change]
        let metadata = source.entityId.flatMap { source.statistics[$0] }
        let periods = [
            "today", "yesterday", "this_week", "last_week", "this_month", "last_month", "this_year", "last_year",
        ]
        return DashboardConfigForm(
            source,
            words: "card.statistic",
            show: collectionKey(source),
            tabs: [DashboardConfigFormTab(.config, [
                field("entity", ["statistic": [:]], required: true),
                select(
                    "stat_type", .list, types.map(\.rawValue), required: true,
                    disabledOptions: Set(types.filter { type in
                        metadata.map { !type.isKept(by: $0) } ?? false
                    }.map(\.rawValue))
                ),
                field(
                    "period",
                    ["period": ["options": .array(periods.map(HADashboardValue.string))]],
                    required: true,
                    visible: when("energy_date_selection", isNot: true)
                ),
                grid(
                    energyKey(visible: when("energy_date_selection", is: true)),
                    flag("energy_date_selection")
                ),
                entityName(),
                grid(icon(), text("unit"), theme()),
            ])],
            finish: { config, data, changed in
                finishCollectionKey(&config, data, changed)
                for key in changed where config[key] == "" {
                    config[key] = nil
                }
            }
        )
    }

    static func distributionCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        // Shares of a whole are of one kind: what is added has to be like the first entity.
        let first = source.entityIds().first.flatMap(source.context.states.entity)
        var filter: [String: HADashboardValue] = ["domain": ["sensor", "number", "input_number", "counter"]]
        if let first {
            filter["domain"] = .string(first.domain)
            filter["device_class"] = DashboardEntityAttributes(first).string("device_class")
                .map(HADashboardValue.string)
        }
        return simple(source, "card.distribution", [
            text("title"),
            flag("expand_legend"),
            rows(
                "entities", .distributionEntity, picker: ["entity": ["filter": [.object(filter)]]],
                label: "card.generic.entities"
            ),
        ])
    }

    static func distributionEntity(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.generic", [entity(), entityName(), color()])
    }

    static func gaugeCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.gauge",
            defaults: ["min": 0, "max": 100],
            show: ["color_mode": .string(GaugeColorMode(source).rawValue)],
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: ["counter", "input_number", "number", "sensor"]),
                field("attribute", ["attribute": [:]], context: ["filter_entity": "entity"]),
                entityName(),
                text("unit"),
                theme(),
                grid(number("min", step: nil), number("max", step: nil)),
                grid(flag("needle"), gaugeColorMode),
                field(
                    "color",
                    ["ui_color": ["default_color": "default", "extra_options": [
                        ["value": "default", "label": .string(
                            source.words.text("card.gauge.selector.color.options.default")
                        )],
                    ]]],
                    visible: when("color_mode", is: "color")
                ),
            ] + gaugeColors(label: true) + [
                interactions(tap: "more-info", actions: entityActions),
            ])],
            finish: { config, data, changed in
                finishGaugeColors(
                    &config, data: data, changed: changed, severity: ["green": 0, "yellow": 0, "red": 0]
                )
                if changed.contains("color_mode"), data["color_mode"] != "color" {
                    config["color"] = nil
                }
            }
        )
    }

    static let entityActions = ["more-info", "navigate", "url", "perform-action", "assist", "none"]
}

/// What the recorder can say of a statistic for one stretch of time.
enum StatisticType: String, CaseIterable, Sendable {
    case mean, min, max, sum, state, change

    func isKept(by metadata: DashboardStatisticMetadata) -> Bool {
        switch self {
        case .mean, .min, .max: metadata.hasMean
        case .sum, .state, .change: metadata.hasSum
        }
    }
}
