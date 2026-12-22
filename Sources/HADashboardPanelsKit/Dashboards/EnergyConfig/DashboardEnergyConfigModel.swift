import HADashboardUIKit
import SwiftUI

/// What the energy configuration's pages share: the configuration as the server keeps it, what
/// the server finds wrong with it, the statistics and forecasts its editors offer, and the saving
/// of it, whole, as the frontend saves it.
@MainActor
final class DashboardEnergyConfigModel<Host: DashboardDashboardsHost>: ObservableObject {
    let host: Host
    @Published private(set) var document: EnergyConfigDocument?
    /// Why the configuration could not be read; `.some(nil)` when the server gave no reason.
    @Published private(set) var failure: String??
    @Published private(set) var validation = EnergyConfigValidation()
    @Published private(set) var statistics: [EnergyStatisticChoice] = []
    /// The entries of the integrations that forecast solar production, by id.
    @Published private(set) var forecastEntries: [(id: String, title: String)] = []

    init(host: Host) {
        self.host = host
    }

    var isAdmin: Bool {
        host.context.hass.user?.isAdmin == true
    }

    func load() async {
        switch await host.dashboards(.energyPreferences) {
        case let .success(value):
            document = EnergyConfigDocument(value: value)
            failure = nil
        case let .failure(error):
            if document == nil {
                failure = .some(error.message)
            }
            return
        }
        async let validationAnswer = host.dashboards(.validateEnergy)
        async let statisticsAnswer = host.dashboards(.statisticIds(type: nil))
        async let infoAnswer = host.dashboards(.energyInfo)
        let (validationResult, statisticsResult, infoResult) = await (validationAnswer, statisticsAnswer, infoAnswer)
        validation = EnergyConfigValidation(value: try? validationResult.get())
        statistics = EnergyStatisticChoice.choices(try? statisticsResult.get())
        await loadForecasts(domains: (try? infoResult.get())?["solar_forecast_domains"]?.arrayValue?
            .compactMap(\.stringValue) ?? [])
    }

    /// `_fetchSolarForecastConfigEntries`: the service entries of the forecasting integrations.
    private func loadForecasts(domains: [String]) async {
        var entries: [(id: String, title: String)] = []
        for domain in domains {
            guard case let .success(value) = await host.dashboards(.configEntries(domain: domain, types: ["service"]))
            else {
                continue
            }
            for entry in value.arrayValue ?? [] {
                if let id = entry["entry_id"]?.stringValue {
                    entries.append((id, entry["title"]?.stringValue ?? domain))
                }
            }
        }
        forecastEntries = entries
    }

    /// Saves an editor's item in its place, or as a new one. What went wrong, when it did.
    func save(_ draft: EnergyConfigDraft) async -> DashboardPanelError? {
        guard let document else {
            return DashboardPanelError(message: nil)
        }
        return await store(document.saving(draft.value, in: draft.group, replacing: draft.original))
    }

    /// Removes an item. What went wrong, when it did.
    func remove(_ item: EnergyConfigItem) async -> DashboardPanelError? {
        guard let changed = document?.removing(item) else {
            return nil
        }
        return await store(changed)
    }

    private func store(_ changed: EnergyConfigDocument) async -> DashboardPanelError? {
        switch await host.dashboards(.saveEnergyPreferences(changed.value)) {
        case let .success(saved):
            // The server answers with the configuration as it now keeps it.
            document = saved.objectValue == nil ? changed : EnergyConfigDocument(value: saved)
            if case let .success(value) = await host.dashboards(.validateEnergy) {
                validation = EnergyConfigValidation(value: value)
            }
            return nil
        case let .failure(error):
            return error
        }
    }

    /// What a statistic is called (`getStatisticLabel`): its entity's name, the name it was
    /// recorded with, or its id.
    func label(ofStatistic id: String) -> String {
        if let name = host.context.hass.states[id]?.attributes["friendly_name"]?.stringValue, !name.isEmpty {
            return name
        }
        return statistics.first { $0.id == id }?.name ?? id
    }

    /// What an item is called: the name it was given, or its statistic's.
    func name(of item: EnergyConfigItem) -> String {
        item.name ?? item.labelStatistic.map(label(ofStatistic:)) ?? item.key
    }

    /// The statistics a field offers, as a picker's items.
    func statisticItems(unitClasses: [String], deviceClasses: [String], excluding: [String]) -> [HAPickerItem] {
        EnergyStatisticChoice.offered(
            statistics,
            unitClasses: unitClasses,
            deviceClasses: deviceClasses,
            excluding: excluding,
            deviceClassOf: { id in host.context.hass.states[id].map(\.deviceClass) }
        )
        .map { HAPickerItem(id: $0.id, primary: label(ofStatistic: $0.id), secondary: $0.id) }
        .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    /// The entities a field offers, as a picker's items.
    func entityItems(domains: [String], deviceClass: String?) -> [HAPickerItem] {
        host.context.hass.states.values
            .filter { domains.contains($0.domain) && (deviceClass == nil || $0.deviceClass == deviceClass) }
            .map { state in
                HAPickerItem(
                    id: state.entityId,
                    primary: state.attributes["friendly_name"]?.stringValue ?? state.entityId,
                    secondary: state.entityId
                )
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }
}
