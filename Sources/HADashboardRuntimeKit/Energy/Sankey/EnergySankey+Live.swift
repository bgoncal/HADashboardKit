/// The diagrams of this moment, from what the live meters read.
public extension EnergySankey {
    /// What a live meter reads now: watts for power, litres a minute for a flow. `nil` without a reading.
    typealias Reading = (_ entityId: String) -> Double?

    /// A device under this share of the total is put together with the others like it.
    private static let smallShare = 0.001
    /// How much may be left over without being drawn, in watts or litres a minute.
    private static let ignoredRest = 1.0

    /// `power-sankey`: electricity, in watts.
    static func power(
        preferences: EnergyDashboardPreferences,
        reading: Reading,
        grouping: EnergySankeyGrouping = EnergySankeyGrouping()
    ) -> EnergySankey {
        func readings(_ sources: [String?]) -> [Double] {
            sources.compactMap { $0.flatMap(reading) }
        }
        let grid = readings(preferences.gridSources.map(\.rateStatistic))
        // A battery that charges reads less than nothing.
        let battery = readings(preferences.batterySources.map(\.rateStatistic)).reduce(0, +)
        let solar = readings(preferences.solarSources.map(\.rateStatistic)).reduce(0) { $0 + max($1, 0) }
        let fromGrid = grid.reduce(0) { $0 + max($1, 0) }
        let toGrid = grid.reduce(0) { $0 + max(-$1, 0) }
        let flows = EnergyFlows.split(EnergyFlowInput(
            fromGrid: fromGrid,
            toGrid: toGrid,
            solar: solar,
            toBattery: max(-battery, 0),
            fromBattery: max(battery, 0)
        ))
        let home = max(0, flows.usedTotal)
        var draft = EnergySankeyDraft()
        draft.addElectricity(
            flows,
            home: home,
            fromGrid: fromGrid,
            toGrid: toGrid,
            solar: solar,
            fromBattery: max(battery, 0),
            toBattery: max(-battery, 0)
        )
        draft.add(
            devices(preferences.devices, of: home, reading: reading),
            to: EnergySankeyDraft.home,
            of: home,
            ignoredRest: ignoredRest,
            grouping: grouping
        )
        return draft.sankey
    }

    /// `water-flow-sankey` and `gas-flow-sankey`: what flows through the meters of one kind, in litres a
    /// minute. A home with one meter starts at it, and has no node of its own.
    ///
    /// - Parameter kind: `.water` or `.gas`.
    static func flow(
        _ kind: EnergySourceKind,
        preferences: EnergyDashboardPreferences,
        reading: Reading,
        grouping: EnergySankeyGrouping = EnergySankeyGrouping()
    ) -> EnergySankey {
        let sources = preferences.resourceSources(kind).compactMap { source in
            source.rateStatistic.map { rate in
                (
                    rate: rate,
                    label: source.name.map(EnergyLabel.name) ?? .statistic(rate),
                    value: max(reading(rate) ?? 0, 0)
                )
            }
        }
        let meters = preferences.resourceDevices(kind)
        let total = sources.isEmpty
            ? meters.filter { $0.includedIn == nil }.reduce(0) { $0 + ($1.rateStatistic.flatMap(reading) ?? 0) }
            : sources.reduce(0) { $0 + $1.value }
        let tint = Node.Tint.category(kind == .gas ? .gas : .water)

        var draft = EnergySankeyDraft()
        for source in sources {
            draft.add(
                Node(id: source.rate, label: source.label, value: source.value, tint: tint, entityId: source.rate),
                place: 0
            )
        }
        var root = EnergySankeyDraft.home
        if sources.count == 1 {
            root = sources[0].rate
        } else {
            sources.forEach { draft.link($0.rate, root) }
            draft.add(
                Node(id: root, label: .locationName, value: max(0, total), tint: .category(.home)),
                place: 1
            )
        }
        draft.add(
            devices(meters, of: total, reading: reading),
            to: root,
            of: total,
            ignoredRest: ignoredRest,
            grouping: grouping
        )
        return draft.sankey
    }

    /// The devices with a live meter. Those that use next to nothing are put together under what they are
    /// part of, unless there is only one.
    private static func devices(
        _ devices: [EnergyDashboardPreferences.Device],
        of total: Double,
        reading: Reading
    ) -> [EnergySankeyDraft.Device] {
        let byStatistic = Dictionary(devices.map { ($0.statistic, $0) }, uniquingKeysWith: { first, _ in first })
        let least = total * smallShare
        let metered = devices.enumerated().compactMap { index, device in
            device.rateStatistic.map { (index: index, device: device, rate: $0, value: reading($0) ?? 0) }
        }
        let drawn = Set(metered.filter { $0.value >= least }.map(\.rate))

        /// The nearest device it is part of that is drawn.
        func parent(of device: EnergyDashboardPreferences.Device) -> String? {
            var above = device.includedIn
            var seen: Set<String> = []
            while let id = above, seen.insert(id).inserted, let device = byStatistic[id] {
                if let rate = device.rateStatistic, drawn.contains(rate) {
                    return rate
                }
                above = device.includedIn
            }
            return nil
        }

        var result: [EnergySankeyDraft.Device] = []
        var small: [(parent: String?, devices: [EnergySankeyDraft.Device])] = []
        for meter in metered where meter.value > 0 {
            let parent = parent(of: meter.device)
            let device = EnergySankeyDraft.Device(
                node: Node(
                    id: meter.rate,
                    label: meter.device.name.map(EnergyLabel.name) ?? .statistic(meter.rate),
                    value: meter.value,
                    tint: .palette(meter.index),
                    entityId: meter.rate
                ),
                parent: parent
            )
            if meter.value >= least {
                result.append(device)
            } else if let index = small.firstIndex(where: { $0.parent == parent }) {
                small[index].devices.append(device)
            } else {
                small.append((parent, [device]))
            }
        }
        for group in small {
            let value = group.devices.reduce(0) { $0 + $1.node.value }
            if group.devices.count == 1 {
                result += group.devices
            } else {
                result.append(EnergySankeyDraft.Device(
                    node: Node(
                        id: "other_\(group.parent ?? EnergySankeyDraft.home)",
                        label: nil,
                        value: value,
                        tint: .other
                    ),
                    parent: group.parent
                ))
            }
        }
        return result
    }
}
