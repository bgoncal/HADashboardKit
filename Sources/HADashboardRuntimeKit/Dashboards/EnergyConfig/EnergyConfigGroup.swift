import Foundation

/// One card of a tab of the energy configuration: a kind of item on a tab, as the grid
/// connections, the gas devices or the water's fixed costs are.
public struct EnergyConfigGroup: Hashable, Sendable {
    public let tab: EnergyConfigTab
    public let kind: EnergyConfigEditorKind

    public init(tab: EnergyConfigTab, kind: EnergyConfigEditorKind) {
        self.tab = tab
        self.kind = kind
    }

    /// The cards of a tab, in the order the page draws them (`_renderTabContent`): the sources,
    /// the fixed costs after the first, the devices last.
    public static func groups(of tab: EnergyConfigTab) -> [EnergyConfigGroup] {
        let kinds: [EnergyConfigEditorKind] = switch tab {
        case .electricity, .unknown: [.grid, .fixedCost, .solar, .home, .battery, .device]
        case .gas: [.gas, .fixedCost, .device]
        case .water: [.water, .fixedCost, .device]
        case .heat: [.heat, .fixedCost, .device]
        }
        return kinds.map { EnergyConfigGroup(tab: tab == .unknown ? .electricity : tab, kind: $0) }
    }

    /// The list the group's items are kept in.
    public var section: EnergyConfigSection {
        switch kind {
        case .device:
            switch tab {
            case .gas: .gasDevices
            case .water: .waterDevices
            case .heat: .heatDevices
            case .electricity, .unknown: .devices
            }
        case .fixedCost: .fixedCosts
        default: .energySources
        }
    }

    /// The `type` the group's items carry in their list; a device carries none.
    public var itemType: String? {
        switch kind {
        case .device: nil
        case .fixedCost: tab.fixedCostType
        default: kind.rawValue
        }
    }

    /// Whether an item of the group's list belongs to the group.
    public func holds(_ item: [String: HADashboardValue]) -> Bool {
        guard let itemType else {
            return true
        }
        return item["type"]?.stringValue == itemType
    }

    /// What an item is found by in its editor's address: a source's first statistic, a device's
    /// statistic, a fixed cost's id.
    public func key(of item: [String: HADashboardValue]) -> String {
        let text = { (name: String) in item[name]?.stringValue.flatMap { $0.isEmpty ? nil : $0 } }
        switch kind {
        case .grid:
            // `primaryStat`
            return text("stat_energy_from") ?? text("stat_energy_to") ?? text("stat_rate") ?? ""
        case .battery:
            // `getBatteryPrimaryStat`: what leaves the battery first, then what enters it.
            return text("stat_energy_from") ?? text("stat_energy_to_home") ?? text("stat_energy_to_grid")
                ?? text("stat_energy_to") ?? text("stat_energy_from_grid") ?? text("stat_energy_from_solar") ?? ""
        case .home:
            return text("stat_energy_to") ?? ""
        case .device:
            return text("stat_consumption") ?? ""
        case .fixedCost:
            return text("id") ?? ""
        case .solar, .gas, .water, .heat, .unknown:
            return text("stat_energy_from") ?? ""
        }
    }

    /// What a new item starts as (the frontend's `empty…EnergyPreference`), its `null`s written
    /// out. A fixed cost is given the id it is made with.
    public func emptyItem(id: String = UUID().uuidString.lowercased()) -> [String: HADashboardValue] {
        var item: [String: HADashboardValue] = [:]
        if let itemType {
            item["type"] = .string(itemType)
        }
        switch kind {
        case .grid:
            for name in [
                "stat_energy_from", "stat_energy_to", "stat_cost", "stat_compensation", "entity_energy_price",
                "number_energy_price", "entity_energy_price_export", "number_energy_price_export",
            ] {
                item[name] = .null
            }
        case .solar:
            item["stat_energy_from"] = ""
            item["config_entry_solar_forecast"] = .null
        case .home:
            item["stat_energy_to"] = ""
        case .battery:
            item["stat_energy_from"] = ""
            item["stat_energy_to"] = ""
        case .gas, .water, .heat:
            item["stat_energy_from"] = ""
            item["stat_cost"] = .null
            item["entity_energy_price"] = .null
            item["number_energy_price"] = .null
        case .device:
            item["stat_consumption"] = ""
        case .fixedCost:
            item["id"] = .string(id)
            item["name"] = ""
            item["number_amount"] = .null
            item["entity_amount"] = .null
            item["period"] = .string(EnergyFixedCostPeriod.day.rawValue)
        case .unknown:
            break
        }
        return item
    }

    /// The fields the group's editor shows, in the frontend's order.
    public var fields: [EnergyConfigField] {
        EnergyConfigField.fields(of: self)
    }

    /// The editor's address for an item, or for a new one.
    public func route(key: String?) -> EnergyConfigRoute {
        EnergyConfigRoute(tab: tab, editor: .init(kind: kind, key: key ?? EnergyConfigRoute.newKey))
    }
}
