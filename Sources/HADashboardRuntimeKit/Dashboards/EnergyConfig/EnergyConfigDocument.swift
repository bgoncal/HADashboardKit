import Foundation

/// The energy configuration as the server keeps it (`EnergyPreferences`): one document of lists,
/// read whole and saved whole, as the frontend saves it (`{...preferences, <list>: […]}`). Only
/// the lists the server sent are sent back, so a server from before a list existed is not handed
/// one it does not know.
public struct EnergyConfigDocument: Equatable, Sendable {
    public private(set) var preferences: [String: HADashboardValue]

    public init(preferences: [String: HADashboardValue] = [:]) {
        self.preferences = preferences
    }

    /// Reads the answer to `energy/get_prefs`.
    public init(value: HADashboardValue?) {
        self.init(preferences: value?.objectValue ?? [:])
    }

    /// The document as `energy/save_prefs` takes it.
    public var value: HADashboardValue {
        .object(preferences)
    }

    private func list(_ section: EnergyConfigSection) -> [[String: HADashboardValue]] {
        (preferences[section.rawValue]?.arrayValue ?? []).map { $0.objectValue ?? [:] }
    }

    /// The items of a card, in their list's order.
    public func items(in group: EnergyConfigGroup) -> [EnergyConfigItem] {
        list(group.section).enumerated().compactMap { index, value in
            group.holds(value) ? EnergyConfigItem(group: group, index: index, value: value) : nil
        }
    }

    /// The item an editor's address names.
    public func item(in group: EnergyConfigGroup, key: String) -> EnergyConfigItem? {
        items(in: group).first { $0.key == key }
    }

    /// Whether nothing at all is set up, which is when the energy dashboard shows its set-up
    /// instead (`energy_sources` and every list of devices empty).
    public var isEmpty: Bool {
        EnergyConfigSection.allCases.filter { $0 != .fixedCosts }.allSatisfy { list($0).isEmpty }
    }

    /// Whether a tab shows its fixed costs: next to a source of their type, or while there are
    /// any left to delete (`_renderFixedCostSettings`).
    public func showsFixedCosts(on tab: EnergyConfigTab) -> Bool {
        guard let type = tab.fixedCostType else {
            return false
        }
        return (list(.energySources) + list(.fixedCosts)).contains { $0["type"]?.stringValue == type }
    }

    /// The cards a tab shows on a server of these features.
    public func groups(on tab: EnergyConfigTab, features: EnergyConfigFeatures) -> [EnergyConfigGroup] {
        EnergyConfigGroup.groups(of: tab).filter {
            $0.kind != .fixedCost || (features.heatAndFixedCosts && showsFixedCosts(on: tab))
        }
    }

    /// Where an item is in its list now: where it was, or once the document was read again, where
    /// the item of its key is (`_sourceIndex`).
    private func index(of item: EnergyConfigItem) -> Int? {
        let items = list(item.group.section)
        if items.indices.contains(item.index), items[item.index] == item.value {
            return item.index
        }
        return self.item(in: item.group, key: item.key)?.index
    }

    /// The document with an item put in the place of another, or added at the end of its list.
    public func saving(
        _ value: [String: HADashboardValue],
        in group: EnergyConfigGroup,
        replacing original: EnergyConfigItem?
    ) -> EnergyConfigDocument {
        var items = list(group.section)
        if let original, let index = index(of: original) {
            items[index] = value
        } else {
            items.append(value)
        }
        var document = self
        document.preferences[group.section.rawValue] = .array(items.map(HADashboardValue.object))
        return document
    }

    /// The document without an item. `nil` when the item is no longer there.
    public func removing(_ item: EnergyConfigItem) -> EnergyConfigDocument? {
        guard let index = index(of: item) else {
            return nil
        }
        var items = list(item.group.section)
        items.remove(at: index)
        var document = self
        document.preferences[item.group.section.rawValue] = .array(items.map(HADashboardValue.object))
        return document
    }

    /// Every statistic the document names, to ask their names and units for
    /// (`getReferencedStatisticIds`, simply every field that starts with `stat_`).
    public var referencedStatisticIds: [String] {
        var ids: [String] = []
        for section in EnergyConfigSection.allCases {
            for item in list(section) {
                for (key, value) in item.sorted(by: { $0.key < $1.key }) where key.hasPrefix("stat_") {
                    if let id = value.stringValue, !id.isEmpty, !ids.contains(id) {
                        ids.append(id)
                    }
                }
            }
        }
        return ids
    }

    /// Every statistic the document names, however deep (`configuredStatisticIds`).
    public var configuredStatisticIds: Set<String> {
        var ids: Set<String> = []
        func collect(_ value: HADashboardValue) {
            value.arrayValue?.forEach(collect)
            for (key, item) in value.objectValue ?? [:] {
                if key.hasPrefix("stat_"), let id = item.stringValue {
                    if !id.isEmpty {
                        ids.insert(id)
                    }
                } else {
                    collect(item)
                }
            }
        }
        collect(value)
        return ids
    }

    /// The unit class the configured gas meters share, volume or energy
    /// (`getEnergyGasUnitClass`): that of the first source, or else device, that has one.
    public func gasUnitClass(statistics: [EnergyStatisticChoice]) -> String? {
        let sources = items(in: EnergyConfigGroup(tab: .gas, kind: .gas)).map { $0.value["stat_energy_from"] }
        let devices = items(in: EnergyConfigGroup(tab: .gas, kind: .device)).map { $0.value["stat_consumption"] }
        return (sources + devices).lazy
            .compactMap { id in statistics.first { $0.id == id?.stringValue }?.unitClass }
            .first { ["volume", "energy"].contains($0) }
    }
}
