import Foundation

/// The helpers page of Home Assistant's settings (`ha-config-helpers`): the entities of the
/// helper domains, and those of the entries of integrations that make helpers (a template, a
/// derivative…), by name.
public struct HelpersTable: Equatable, Sendable {
    public let rows: [HelpersTableRow]

    /// - Parameters:
    ///   - helperEntries: the entries of the integrations that make helpers.
    ///   - name: an entity's name as the frontend writes it.
    ///   - isEditable: whether a helper's state says it was made in the interface (its `editable`
    ///     attribute), read from the states as they are. The snapshot only keeps the attributes
    ///     the strategies read (``StrategyStateAttribute``), `editable` not among them, so a host
    ///     with a server hands this; without it the snapshot's own attributes are read.
    public init(
        registries: ConfigRegistries,
        helperEntries: [ConfigEntry],
        hass: HomeAssistantSnapshot,
        isEditable: ((String) -> Bool?)? = nil,
        name: (String) -> String
    ) {
        let helperDomains = Set(HelperDomain.allCases.map(\.rawValue))
        let entries = Dictionary(registries.entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        let scope = ConfigCategoryScope.helpers.rawValue
        var rows = hass.entityIds
            .filter { entityId in helperDomains.contains(String(entityId.prefix { $0 != "." })) }
            .map { entityId in
                let state = hass.states[entityId]
                return HelpersTableRow(
                    entityId: entityId,
                    name: name(entityId),
                    type: String(entityId.prefix { $0 != "." }),
                    isEditable: isEditable?(entityId) ?? state?.attributes["editable"]?.boolValue ?? false,
                    categoryId: entries[entityId]?.categories[scope]
                )
            }
        let listed = Set(rows.map(\.entityId))
        let helperEntryDomains = Dictionary(
            helperEntries.map { ($0.entryId, $0.domain) },
            uniquingKeysWith: { first, _ in first }
        )
        for entity in registries.entities where !listed.contains(entity.entityId) {
            guard let entryId = entity.configEntryId, let domain = helperEntryDomains[entryId] else {
                continue
            }
            rows.append(HelpersTableRow(
                entityId: entity.entityId,
                name: hass.states[entity.entityId] != nil ? name(entity.entityId) : entity.name ?? entity
                    .originalName ?? entity.entityId,
                type: domain,
                isEditable: true,
                categoryId: entity.categories[scope]
            ))
        }
        self.rows = rows.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
