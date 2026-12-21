import Foundation
import HAKit

/// The entities table of Home Assistant's settings (`ha-config-entities`): every entity in the
/// registry, the disabled ones among them, and those with a state but no entry, which cannot be
/// changed here.
public struct EntitiesTable: Equatable, Sendable {
    public let rows: [EntitiesTableRow]

    /// - Parameters:
    ///   - stateIds: the entities that have a state.
    ///   - state: an entity's state.
    ///   - name: an entity's name as the frontend writes it, from its state.
    ///   - integrationName: an integration's name, by its domain.
    public init(
        registries: ConfigRegistries,
        hass: HomeAssistantSnapshot,
        stateIds: [String],
        state: (String) -> HAEntity?,
        name: (String, HAEntity) -> String,
        integrationName: (String) -> String
    ) {
        let registered = Set(registries.entities.map(\.entityId))
        var rows = registries.entities.map { entry in
            let entity = state(entry.entityId)
            let device = registries.device(entry.deviceId)
            let deviceName = device?.displayName
            let rowName = entry.name ?? (entry.hasEntityName ? nil : entry.originalName)
                ?? entity.map { name(entry.entityId, $0) }
                ?? entry.originalName
                ?? deviceName
                ?? entry.entityId
            return EntitiesTableRow(
                entityId: entry.entityId,
                name: rowName,
                deviceName: deviceName,
                areaName: hass.area(registries.areaId(of: entry))?.name,
                integrationName: integrationName(entry.platform),
                isDisabled: entry.disabledBy != nil,
                isHidden: entry.isHidden,
                isUnavailable: entity?.state == "unavailable",
                isRestored: entity?.attributes["restored"] as? Bool == true,
                isReadOnly: false,
                isAvailable: entity.map { $0.state != "unavailable" } ?? false
            )
        }
        for entityId in stateIds where !registered.contains(entityId) {
            guard let entity = state(entityId) else {
                continue
            }
            rows.append(EntitiesTableRow(
                entityId: entityId,
                name: name(entityId, entity),
                integrationName: integrationName(entity.domain),
                isUnavailable: entity.state == "unavailable",
                isRestored: entity.attributes["restored"] as? Bool == true,
                isReadOnly: true,
                isAvailable: entity.state != "unavailable"
            ))
        }
        self.rows = rows.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    public func rows(matching query: String, status: Set<EntityStatusFilter>) -> [EntitiesTableRow] {
        rows.filter { $0.passes(status) && $0.matches(query) }
    }
}
