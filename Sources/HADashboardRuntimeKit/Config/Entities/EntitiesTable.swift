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
        let deviceNames = Dictionary(grouping: registries.devices.compactMap(\.displayName)) { $0 }
        var rows = registries.entities.map { entry in
            let entity = state(entry.entityId)
            let device = registries.device(entry.deviceId)
            let deviceName = device?.displayName
            let areaName = hass.area(registries.areaId(of: entry))?.name
            let isDuplicated = deviceName.map { (deviceNames[$0]?.count ?? 0) > 1 } ?? false
            let rowName = entry.name ?? (entry.hasEntityName ? nil : entry.originalName)
                ?? entity.map { name(entry.entityId, $0) }
                ?? entry.originalName
                ?? deviceName
                ?? entry.entityId
            return EntitiesTableRow(
                entityId: entry.entityId,
                name: rowName,
                deviceName: deviceName,
                areaName: areaName,
                deviceFullName: isDuplicated ? Self.fullName(deviceName, in: areaName) : deviceName,
                domainName: integrationName(Self.domain(of: entry.entityId)),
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
                domainName: integrationName(entity.domain),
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

    /// The rows by the values of a column, in the order of their names; those without one are last.
    /// - Parameter statusName: what a status is called, which titles the groups of the status columns.
    public static func groups(
        of rows: [EntitiesTableRow],
        by grouping: EntitiesTableGrouping,
        statusName: (EntityStatusFilter) -> String
    ) -> [TableGroup<EntitiesTableRow>] {
        // The rows come sorted by name, which grouping keeps.
        let values = Dictionary(rows.map { row in
            let title: String? = switch grouping {
            case .none: nil
            case .device: row.deviceFullName
            case .area: row.areaName
            case .integration: row.integrationName
            case .domain: row.domainName
            case .availability: statusName(row.isAvailable ? .available : .unavailable)
            case .visibility: statusName(row.isHidden ? .hidden : .visible)
            case .enabled: statusName(row.isDisabled ? .disabled : .enabled)
            }
            return (row.id, title.map(TableValue.text))
        }, uniquingKeysWith: { first, _ in first })
        return TableGroup.groups(of: rows) { values[$0.id] ?? nil }
    }

    private static func fullName(_ deviceName: String?, in areaName: String?) -> String? {
        guard let deviceName, let areaName else {
            return deviceName
        }
        return "\(deviceName) (\(areaName))"
    }

    private static func domain(of entityId: String) -> String {
        String(entityId.prefix { $0 != "." })
    }
}
