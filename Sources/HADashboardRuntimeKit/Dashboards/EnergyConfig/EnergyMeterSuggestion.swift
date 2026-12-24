import Foundation

/// An energy, gas or water sensor with statistics that is not in the energy dashboard yet
/// (`EnergyMeterSuggestion` of `energy_suggestions.ts`). Its device class decides the tab it is
/// suggested on; the user picks what it is when it can be more than one thing.
public struct EnergyMeterSuggestion: Identifiable, Equatable, Sendable {
    public let statisticId: String
    public let tab: EnergyConfigTab
    public let slots: [EnergySuggestionSlot]

    public var id: String { statisticId }

    public init(statisticId: String, tab: EnergyConfigTab, slots: [EnergySuggestionSlot]) {
        self.statisticId = statisticId
        self.tab = tab
        self.slots = slots
    }

    /// The meters to suggest (`computeEnergySuggestions`). A meter is left out when it is
    /// configured, or when a configured one is made of it or it of a configured one (a utility
    /// meter's `source`).
    ///
    /// - Parameter attribute: An attribute of an entity's state.
    public static func suggestions(
        for document: EnergyConfigDocument,
        statistics: [EnergyStatisticChoice],
        dismissed: [String] = [],
        attribute: (_ entityId: String, _ name: String) -> String?
    ) -> [EnergyMeterSuggestion] {
        let configured = document.configuredStatisticIds
        let configuredSources = Set(configured.compactMap { attribute($0, "source") })
        let electricity = EnergySuggestionSlot.electricity(
            hasHome: !document.items(in: EnergyConfigGroup(tab: .electricity, kind: .home)).isEmpty
        )
        let gasUnitClass = document.gasUnitClass(statistics: statistics)
        return statistics.compactMap { choice in
            guard choice.hasSum, !configured.contains(choice.id), !configuredSources.contains(choice.id),
                  !dismissed.contains(choice.id),
                  attribute(choice.id, "source").map(configured.contains) != true else {
                return nil
            }
            switch (attribute(choice.id, "device_class"), choice.unitClass) {
            case ("energy", "energy"):
                return EnergyMeterSuggestion(statisticId: choice.id, tab: .electricity, slots: electricity)
            case ("gas", "volume") where gasUnitClass != "energy":
                return EnergyMeterSuggestion(statisticId: choice.id, tab: .gas, slots: [.gas, .gasDevice])
            case ("water", "volume"):
                return EnergyMeterSuggestion(statisticId: choice.id, tab: .water, slots: [.water, .waterDevice])
            default:
                return nil
            }
        }
    }

    /// The dismissed meters with new ones added, without those that no longer exist
    /// (`updateDismissedSuggestions`).
    public static func dismissing(
        _ ids: [String],
        from dismissed: [String],
        statistics: [EnergyStatisticChoice]
    ) -> [String] {
        let existing = Set(statistics.map(\.id))
        return dismissed.filter { !ids.contains($0) && existing.contains($0) } + ids
    }

    /// Reads the dismissed meters from what is kept for the user under `energy`.
    public static func dismissed(from userData: HADashboardValue?) -> [String] {
        userData?["dismissed_suggestions"]?.arrayValue?.compactMap(\.stringValue) ?? []
    }

    /// What is kept for the user under `energy`.
    public static func userData(dismissed: [String]) -> HADashboardValue {
        ["dismissed_suggestions": .array(dismissed.map(HADashboardValue.string))]
    }
}
