import Foundation

/// The helpers page of Home Assistant's settings (`ha-config-helpers`), by name: the entities of
/// the helper domains, those of the integrations that make helpers (a template, a derivative…),
/// the entries of these integrations that have no entity, and their disabled entities.
public struct HelpersTable: Equatable, Sendable {
    public let rows: [HelpersTableRow]

    /// - Parameters:
    ///   - helperEntries: the entries of the integrations that make helpers.
    ///   - integrations: the integrations that make helpers, and the entities they provide. Without
    ///     them only the entities of `helperEntries` are known to be helpers.
    ///   - attributes: a helper's attributes as they are, for `editable` (made in the interface)
    ///     and `restored` (no longer provided). The snapshot only keeps the attributes the
    ///     strategies read (``StrategyStateAttribute``), neither among them, so a host with a
    ///     server hands this; without it the snapshot's own attributes are read.
    ///   - name: an entity's name as the frontend writes it.
    public init(
        registries: ConfigRegistries,
        helperEntries: [ConfigEntry],
        integrations: HelperIntegrations = HelperIntegrations(),
        hass: HomeAssistantSnapshot,
        attributes: ((_ entityId: String, _ attribute: String) -> Bool?)? = nil,
        name: (String) -> String
    ) {
        let helperDomains = Set(HelperDomain.allCases.map(\.rawValue))
        let registered = Dictionary(
            registries.entities.map { ($0.entityId, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let entriesById = Dictionary(helperEntries.map { ($0.entryId, $0) }, uniquingKeysWith: { first, _ in first })
        let scope = ConfigCategoryScope.helpers.rawValue

        func flag(_ entityId: String, _ attribute: String) -> Bool {
            attributes?(entityId, attribute) ?? hass.states[entityId]?.attributes[attribute]?.boolValue ?? false
        }
        func helperEntry(of entity: ConfigEntity?) -> ConfigEntry? {
            entity?.configEntryId.flatMap { entriesById[$0] }
        }
        func isOfHelperIntegration(_ entity: ConfigEntity) -> Bool {
            integrations.domains.contains(entity.platform) || helperEntry(of: entity) != nil
        }

        var usedEntries = Set<String>()
        var rows: [HelpersTableRow] = []
        for entityId in hass.entityIds {
            let domain = String(entityId.prefix { $0 != "." })
            let entity = registered[entityId]
            let source = integrations.sources[entityId]
            guard helperDomains.contains(domain)
                || (source != nil || entity.map(isOfHelperIntegration) == true) && !flag(entityId, "restored") else {
                continue
            }
            let entry = helperEntry(of: entity)
            if let entry {
                usedEntries.insert(entry.entryId)
            }
            let platform = entity?.platform ?? ""
            rows.append(HelpersTableRow(
                entityId: entityId,
                name: name(entityId),
                type: entry?.domain ?? (platform.isEmpty ? source ?? domain : platform),
                isEditable: entry != nil || flag(entityId, "editable"),
                categoryId: entity?.categories[scope]
            ))
        }

        // The entries of a helper that could not be set up, or whose entity is not there yet. The
        // first entity of an entry says whether it is only disabled, as in the frontend.
        for entry in helperEntries where !usedEntries.contains(entry.entryId) {
            let entity = registries.entities.first { $0.configEntryId == entry.entryId }
            if entity?.disabledBy == nil {
                rows.append(HelpersTableRow(entry: entry))
            }
        }

        let listed = Set(rows.map(\.id))
        for entity in registries.entities
            where entity.disabledBy != nil && isOfHelperIntegration(entity) && !listed.contains(entity.entityId) {
            rows.append(HelpersTableRow(
                entityId: entity.entityId,
                name: entity.name ?? entity.originalName ?? entity.entityId,
                type: entity.platform,
                categoryId: entity.categories[scope],
                isDisabled: true
            ))
        }
        self.rows = rows.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
