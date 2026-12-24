/// The diagrams of a stretch, from what the meters grew by.
public extension EnergySankey {
    /// What the meters have to have grown by to be drawn.
    private static let least = 0.01

    /// `energy-sankey`: electricity, in kWh.
    static func energy(
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        grouping: EnergySankeyGrouping = EnergySankeyGrouping()
    ) -> EnergySankey {
        let sum = EnergySumData(preferences: preferences, changes: changes)
        let flows = EnergyConsumption(sum).total
        var draft = EnergySankeyDraft()
        let home = max(0, flows.usedTotal)
        draft.addElectricity(
            flows,
            home: home,
            fromGrid: preferences.hasGridSource ? sum.total(.fromGrid) ?? 0 : 0,
            toGrid: sum.total(.toGrid) ?? 0,
            solar: sum.total(.solar) ?? 0,
            fromBattery: sum.total(.fromBattery) ?? 0,
            toBattery: sum.total(.toBattery) ?? 0
        )
        draft.add(
            devices(preferences.devices, changes: changes),
            to: EnergySankeyDraft.home,
            of: home,
            ignoredRest: 0,
            grouping: grouping
        )
        return draft.sankey
    }

    /// `water-sankey` and `gas-sankey`: what the meters of one kind grew by, in their own unit.
    ///
    /// - Parameter kind: `.water` or `.gas`.
    static func resource(
        _ kind: EnergySourceKind,
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        grouping: EnergySankeyGrouping = EnergySankeyGrouping()
    ) -> EnergySankey {
        let sources = preferences.resourceSources(kind)
        let meters = preferences.resourceDevices(kind)
        // One that is part of another is counted there.
        let used = meters.filter { $0.includedIn == nil }.reduce(0) { $0 + (changes.growth($1.statistic) ?? 0) }
        let supplied = sources.reduce(0) { $0 + (changes.growth($1.statistic) ?? 0) }
        let home = max(0, used, supplied)

        var draft = EnergySankeyDraft()
        draft.add(Node(
            id: EnergySankeyDraft.home,
            label: .locationName,
            value: home,
            tint: .category(.home)
        ), place: 1)
        for source in sources {
            let value = changes.growth(source.statistic) ?? 0
            guard value >= least else {
                continue
            }
            let id = "source-\(source.statistic)"
            draft.add(Node(
                id: id,
                label: source.name.map(EnergyLabel.name) ?? .statistic(source.statistic),
                value: value,
                tint: .category(kind == .gas ? .gas : .water),
                entityId: entityId(source.statistic)
            ), place: 0)
            draft.link(id, EnergySankeyDraft.home, value)
        }
        draft.add(
            devices(meters, changes: changes),
            to: EnergySankeyDraft.home,
            of: home,
            ignoredRest: 0,
            grouping: grouping
        )
        return draft.sankey
    }

    private static func devices(
        _ devices: [EnergyDashboardPreferences.Device],
        changes: EnergyChanges
    ) -> [EnergySankeyDraft.Device] {
        devices.enumerated().compactMap { index, device in
            let value = changes.growth(device.statistic) ?? 0
            guard value >= least else {
                return nil
            }
            return EnergySankeyDraft.Device(
                node: Node(
                    id: device.statistic,
                    label: device.label,
                    value: value,
                    tint: .palette(index),
                    entityId: entityId(device.statistic)
                ),
                parent: device.includedIn
            )
        }
    }

    /// The entity a statistic is of. `nil` for one from outside, whose id has a colon in it.
    private static func entityId(_ statistic: String) -> String? {
        statistic.contains(":") ? nil : statistic
    }
}

extension EnergyDashboardPreferences {
    func resourceSources(_ kind: EnergySourceKind) -> [EnergyResourceSource] {
        kind == .gas ? gasSources : waterSources
    }

    func resourceDevices(_ kind: EnergySourceKind) -> [Device] {
        kind == .gas ? gasDevices : waterDevices
    }
}

extension EnergySankeyDraft {
    /// Adds the sources of electricity, the home, and what went into the battery and back to the grid. What
    /// is nothing is left out when the diagram is drawn.
    mutating func addElectricity(
        _ flows: EnergyFlows,
        home: Double,
        fromGrid: Double,
        toGrid: Double,
        solar: Double,
        fromBattery: Double,
        toBattery: Double
    ) {
        func node(_ id: String, _ label: EnergyLabel, _ value: Double, _ category: EnergySourcesTableCategory) -> Node {
            Node(id: id, label: label, value: value, tint: .category(category))
        }
        add(node(Self.home, .locationName, home, .home), place: 1)
        add(node("battery", .phrase(.battery), fromBattery, .batteryOut), place: 0)
        flow("battery", Self.home, flows.usedBattery)
        add(node("battery_in", .phrase(.battery), toBattery, .batteryIn), place: 1)
        flow("grid", "battery_in", flows.gridToBattery)
        flow("solar", "battery_in", flows.solarToBattery)
        add(node("grid", .phrase(.grid), fromGrid, .gridConsumption), place: 0)
        flow("grid", Self.home, flows.usedGrid)
        add(node("solar", .phrase(.solar), solar, .solar), place: 0)
        flow("solar", Self.home, flows.usedSolar)
        add(node("grid_return", .phrase(.grid), toGrid, .gridReturn), place: 1)
        flow("battery", "grid_return", flows.batteryToGrid)
        flow("solar", "grid_return", flows.solarToGrid)
    }

    /// One that is nothing would still pull its end towards its start.
    private mutating func flow(_ source: String, _ target: String, _ value: Double) {
        if value > 0 {
            link(source, target, value)
        }
    }
}
