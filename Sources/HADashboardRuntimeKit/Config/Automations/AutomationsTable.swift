import Foundation

/// The automations, the scenes or the scripts, as their page lists them: every entity of the
/// domain, with its area, category, labels and when it last ran, by name, grouped by category as
/// the frontend groups them.
public struct AutomationsTable: Equatable, Sendable {
    public let kind: ConfigAutomationKind
    public let rows: [AutomationsTableRow]

    /// - Parameters:
    ///   - entities: the entity registry in full, for the categories, labels and areas.
    ///   - hass: the home as of the last time it was read whole: which entities there are, and
    ///     their areas.
    ///   - live: an entity's state as it is now. The snapshot is as old as the dashboard and only
    ///     keeps the attributes the strategies read (``StrategyStateAttribute``), `last_triggered`
    ///     not among them, so a host with a server hands this; without it the snapshot's own
    ///     states are read.
    ///   - name: an entity's name as the frontend writes it.
    public init(
        kind: ConfigAutomationKind,
        registries: ConfigRegistries,
        hass: HomeAssistantSnapshot,
        live: ((String) -> AutomationsLiveState?)? = nil,
        name: (String) -> String
    ) {
        self.kind = kind
        let entries = Dictionary(registries.entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        self.rows = hass.entityIds
            .filter { Domain(entityId: $0) == kind.domain }
            .compactMap { entityId in
                guard let snapshot = hass.states[entityId] else {
                    return nil
                }
                let state = live?(entityId) ?? AutomationsLiveState(
                    state: snapshot.state,
                    lastTriggered: snapshot.attributes["last_triggered"]?.stringValue
                )
                let entry = entries[entityId]
                return AutomationsTableRow(
                    entityId: entityId,
                    name: name(entityId),
                    areaName: entry.flatMap { hass.area(registries.areaId(of: $0))?.name },
                    categoryId: entry?.categories[kind.categoryScope.rawValue],
                    labelIds: entry?.labels ?? [],
                    lastTriggered: state.lastRun(of: kind),
                    isEnabled: kind != .automation || state.state == "on",
                    isUnavailable: state.state == "unavailable"
                )
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The rows a search leaves, a group for each category in the order given, then those in none.
    /// - Parameter entityIds: the only entities to list, as those that use a blueprint; every one
    ///   when `nil`.
    public func groups(
        matching query: String,
        categories: [ConfigCategory],
        among entityIds: Set<String>? = nil
    ) -> [AutomationsTableGroup] {
        let rows = rows.filter { $0.matches(query) && entityIds?.contains($0.entityId) ?? true }
        let known = Set(categories.map(\.categoryId))
        var groups = categories.compactMap { category -> AutomationsTableGroup? in
            let inCategory = rows.filter { $0.categoryId == category.categoryId }
            return inCategory.isEmpty ? nil : AutomationsTableGroup(category: category, rows: inCategory)
        }
        let uncategorized = rows.filter { $0.categoryId.map { !known.contains($0) } ?? true }
        if !uncategorized.isEmpty {
            groups.append(AutomationsTableGroup(category: nil, rows: uncategorized))
        }
        return groups
    }
}
