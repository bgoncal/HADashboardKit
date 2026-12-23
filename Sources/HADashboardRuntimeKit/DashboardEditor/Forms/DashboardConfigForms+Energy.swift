import HADashboardKit

/// The cards of the energy dashboard, and the key that ties a card to the date picked for one.
@MainActor
extension DashboardConfigForms {
    static func energyCard(_ type: DashboardCardType, _ source: DashboardConfigFormSource) -> DashboardConfigForm? {
        let kind: (words: String, schema: Schema)
        switch type {
        case .energyDateSelection:
            kind = (type.rawValue, [grid(
                select("vertical_opening_direction", .list, ["auto", "up", "down"]),
                select("opening_direction", .list, ["auto", "right", "left", "center"]),
                flag("disable_compare"),
                flag("show_combine_sources"),
                energyKey()
            )])
        case .energyDevicesGraph, .gasDevicesGraph, .waterDevicesGraph, .heatDevicesGraph:
            kind = ("energy-devices-graph", [text("title"), grid(
                select("modes", .list, ["bar", "pie"], multiple: true),
                flag("hide_compound_stats"),
                flag("expand_legend"),
                number("max_devices", min: 1),
                energyKey()
            )])
        case .energyDevicesDetailGraph, .gasDevicesDetailGraph, .waterDevicesDetailGraph, .heatDevicesDetailGraph:
            kind = ("energy-devices-graph", [text("title"), grid(
                flag("expand_legend"), number("max_devices", min: 1), energyKey()
            )])
        case .energySankey, .powerSankey, .waterSankey, .gasSankey, .heatSankey, .energyResourceSankey,
             .waterFlowSankey, .gasFlowSankey, .energyResourceFlowSankey:
            kind = ("energy-sankey", [text("title"), grid(
                select("layout", .list, ["auto", "vertical", "horizontal"]),
                grid(
                    flag("group_by_floor"),
                    flag("group_by_area"),
                    flag("show_values"),
                    flag("show_untracked", default: true),
                    flag("combine_sources", default: type == .energySankey || type == .powerSankey)
                ),
                number("max_devices", min: 1),
                energyKey()
            )])
        case .energySourcesTable:
            kind = (type.rawValue, [text("title"), grid(
                select(
                    "types", .list, ["grid", "solar", "battery", "home", "gas", "heat", "water"], multiple: true
                ),
                flag("show_only_totals"),
                flag("combine_sources", label: "card.generic.combine_sources"),
                energyKey()
            )])
        case .energyCompare, .energyDistribution, .energyUsageGraph, .energySolarGraph, .energyResourceGraph,
             .energyGasGraph, .energyHeatGraph, .energyWaterGraph, .powerSourcesGraph, .energyGridBalance,
             .energyCarbonGauge, .energyGridNeutralityGauge, .energySelfSufficiencyGauge, .energySolarConsumedGauge:
            kind = (type.rawValue, energyGraph(type))
        default:
            return nil
        }
        return DashboardConfigForm(
            source,
            words: "card.\(kind.words)",
            show: collectionKey(source),
            tabs: [DashboardConfigFormTab(.config, kind.schema)],
            finish: finishCollectionKey
        )
    }

    private static func energyGraph(_ type: DashboardCardType) -> Schema {
        var schema: Schema = type == .energyCompare ? [] : [text("title")]
        if type == .powerSourcesGraph || type == .energyUsageGraph {
            schema += [
                flag("show_legend", default: true),
                flag("expand_legend", visible: when("show_legend", isNot: false)),
            ]
        }
        if type == .energyDistribution {
            schema.append(flag("link_dashboard"))
        }
        let combining: Set<DashboardCardType> = [
            .energyUsageGraph, .energySolarGraph, .energyResourceGraph, .energyGasGraph, .energyHeatGraph,
            .energyWaterGraph, .powerSourcesGraph,
        ]
        if combining.contains(type) {
            schema.append(flag("combine_sources", default: type == .powerSourcesGraph))
        }
        return schema + [energyKey()]
    }

    /// The key is shown without the prefix every one has.
    static func collectionKey(_ source: DashboardConfigFormSource) -> [String: HADashboardValue] {
        guard let key = source.string("collection_key"), key.hasPrefix(keyPrefix) else {
            return [:]
        }
        return ["collection_key": .string(String(key.dropFirst(keyPrefix.count)))]
    }
}

extension DashboardConfigForms {
    static let keyPrefix = "energy_"

    static func energyKey(visible: HADashboardValue? = nil) -> HADashboardValue {
        text("collection_key", prefix: keyPrefix, visible: visible)
    }

    static let finishCollectionKey: DashboardConfigForm.Finish = { config, _, changed in
        guard changed.contains("collection_key") else {
            return
        }
        dropEmpty("collection_key", in: &config)
        if let key = config["collection_key"]?.stringValue {
            config["collection_key"] = .string(keyPrefix + key)
        }
    }
}
