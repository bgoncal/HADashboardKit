import Foundation
import HAKit

/// The devices table of Home Assistant's settings (`ha-config-devices-dashboard`): every device,
/// with what its columns say, searched, filtered and grouped as the table allows on a phone.
public struct DevicesTable: Equatable, Sendable {
    public let rows: [DevicesTableRow]

    /// - Parameters:
    ///   - unnamed: what to call a device without a name.
    ///   - integrationName: an integration's name, by its domain.
    ///   - state: an entity's state, to find a device's battery.
    public init(
        registries: ConfigRegistries,
        hass: HomeAssistantSnapshot,
        unnamed: String,
        integrationName: (String) -> String,
        state: (String) -> HAEntity?
    ) {
        let name: (ConfigDevice) -> String = { $0.displayName ?? unnamed }
        self.rows = registries.devices.map { device in
            let area = hass.area(device.areaId)
            let domains = registries.domains(of: device)
            let battery = registries.entities(ofDevice: device.id)
                .filter { $0.disabledBy == nil }
                .map(\.entityId)
                .sorted()
                .first { entityId in
                    guard let entity = state(entityId), Domain(entityId: entityId) == .sensor else {
                        return false
                    }
                    return entity.attributes["device_class"] as? String == "battery"
                }
            return DevicesTableRow(
                device: device,
                name: name(device),
                areaName: area?.name,
                floorName: area?.floorId.flatMap { floorId in hass.floors.first { $0.floorId == floorId }?.name },
                integrationNames: domains.map(integrationName),
                domains: domains,
                parentDeviceName: registries.device(device.parentDeviceId).map(name),
                viaDeviceName: registries.device(device.viaDeviceId).map(name),
                batteryEntityId: battery
            )
        }
        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The rows a search and the filters leave, by name. Disabled devices only when asked for, as
    /// the table's status filter has it.
    public func rows(
        matching query: String,
        showingDisabled: Bool,
        integration: String? = nil,
        areaId: String? = nil
    ) -> [DevicesTableRow] {
        rows.filter { row in
            (showingDisabled || row.device.disabledBy == nil)
                && (integration.map(row.domains.contains) ?? true)
                && (areaId.map { row.device.areaId == $0 } ?? true)
                && row.matches(query)
        }
    }

    /// Rows grouped as asked, groups by name and the rows without a value last, as the table's
    /// "Ungrouped". A single group named `nil` when nothing groups them.
    public static func groups(
        of rows: [DevicesTableRow],
        by grouping: DevicesTableGrouping
    ) -> [DevicesTableGroup] {
        let key: (DevicesTableRow) -> String? = switch grouping {
        case .none: { _ in nil }
        case .area: \.areaName
        case .integration: { $0.integrationNames.first }
        case .manufacturer: \.device.manufacturer
        }
        guard grouping != .none else {
            return [DevicesTableGroup(title: nil, rows: rows)]
        }
        let grouped = Dictionary(grouping: rows, by: key)
        let titles = grouped.keys.compactMap { $0 }.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        var groups = titles.map { DevicesTableGroup(title: $0, rows: grouped[$0] ?? []) }
        if let ungrouped = grouped[nil], !ungrouped.isEmpty {
            groups.append(DevicesTableGroup(title: nil, rows: ungrouped))
        }
        return groups
    }
}
