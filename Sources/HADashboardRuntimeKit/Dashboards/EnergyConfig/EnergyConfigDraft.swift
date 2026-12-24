import Foundation

/// An item of the energy configuration while its editor is open: what it started as, and what is
/// filled in. Fields the editor does not show stay as they were.
public struct EnergyConfigDraft: Equatable, Sendable {
    public let group: EnergyConfigGroup
    public let original: EnergyConfigItem?
    public var value: [String: HADashboardValue]
    private let start: [String: HADashboardValue]

    /// The editor of an item, or of a new one.
    public init(group: EnergyConfigGroup, item: EnergyConfigItem?, newId: String = UUID().uuidString.lowercased()) {
        self.group = group
        self.original = item
        self.value = item?.value ?? group.emptyItem(id: newId)
        self.start = value
    }

    /// The editor of a new item with a statistic already filled in, which counts as a change.
    public init(adding statisticId: String, as slot: EnergySuggestionSlot) {
        self.init(group: slot.group, item: nil)
        setText(statisticId, for: slot.field)
    }

    public var isDirty: Bool {
        value != start
    }

    public func text(_ key: String) -> String {
        value[key]?.stringValue ?? ""
    }

    /// Sets a statistic, an entity or a name. An optional field that is emptied is taken out of
    /// the item, as the frontend leaves `undefined` out; a required one, and one the item is
    /// written with `null`s, keeps its place.
    public mutating func setText(_ text: String?, for key: String) {
        let trimmed = text.flatMap { $0.isEmpty ? nil : $0 }
        if let trimmed {
            value[key] = .string(trimmed)
        } else if let empty = group.emptyItem()[key] {
            value[key] = empty
        } else {
            value[key] = nil
        }
    }

    public mutating func setNumber(_ number: Double?, for key: String) {
        value[key] = number.map(HADashboardValue.number)
    }

    public func costChoice(_ keys: EnergyConfigCostKeys) -> EnergyConfigCostChoice {
        keys.choice(of: value)
    }

    /// The solar forecasts chosen; none is written as `null`.
    public var solarForecasts: [String] {
        get {
            value["config_entry_solar_forecast"]?.arrayValue?.compactMap(\.stringValue) ?? []
        }
        set {
            value["config_entry_solar_forecast"] = newValue.isEmpty
                ? .null
                : .array(newValue.map(HADashboardValue.string))
        }
    }

    /// Whether the item can be saved (each editor's `valid`): its required fields are filled, a
    /// grid connection measures something, and a static price is a number.
    public func isValid(
        costChoices: [String: EnergyConfigCostChoice] = [:],
        powerType: EnergyPowerType? = nil,
        batteryMode: EnergyBatteryMode? = nil
    ) -> Bool {
        let power = powerType ?? EnergyPowerConfig.type(of: value)
        let isByDirection = group.kind == .battery && (batteryMode ?? EnergyBattery.mode(of: value)) == .directions
        for field in group.fields {
            // A battery measured by direction has neither totals nor a single power measurement.
            if isByDirection, field.kind == .power(words: "battery.dialog") || field.key.hasPrefix("stat_energy_") {
                continue
            }
            switch field.kind {
            case .batteryMeasurement:
                if isByDirection, !EnergyBattery.areDirectionsValid(value) {
                    return false
                }
            case .capacity:
                break
            case .power:
                if !EnergyPowerConfig.isValid(power, sensors: EnergyPowerConfig.sensors(of: value)) {
                    return false
                }
            case let .cost(keys):
                let choice = costChoices[field.key] ?? keys.choice(of: value)
                switch choice {
                case .none:
                    break
                case .statistic:
                    if keys.statistic.map({ text($0).isEmpty }) ?? true {
                        return false
                    }
                case .entity:
                    if text(keys.entity).isEmpty {
                        return false
                    }
                case .number:
                    if value[keys.number]?.doubleValue == nil {
                        return false
                    }
                }
            default:
                if field.isRequired, text(field.key).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    return false
                }
            }
        }
        if group.kind == .grid {
            // A grid connection measures something: energy in or out, or power.
            return !["stat_energy_from", "stat_energy_to"].allSatisfy { text($0).isEmpty } || power != .none
        }
        return true
    }

    /// The statistics other items of the card already use for a field, which the field does not
    /// offer again (`excludeStatistics`).
    public func excludedStatistics(for key: String, among items: [EnergyConfigItem]) -> [String] {
        items.filter { $0.index != original?.index }.compactMap { $0.value[key]?.stringValue }.filter { !$0.isEmpty }
    }
}
