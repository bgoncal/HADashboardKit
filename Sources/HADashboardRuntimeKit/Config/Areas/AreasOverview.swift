import Foundation

/// The areas page (`ha-config-areas-dashboard`): the floors with their areas, the areas on no
/// floor, and what each area holds.
public struct AreasOverview: Equatable, Sendable {
    /// The floors, each with its areas, in the order the user arranged them.
    public let floors: [AreasOverviewFloor]
    /// The areas on no floor: "Other areas" under floors, or the only list when there are none.
    public let otherAreas: [DashboardArea]
    /// What each area holds, by its id.
    public let stats: [String: AreaStats]

    /// `getAreasFloorHierarchy` and `_processAreasStats`, over what the server holds.
    public init(hass: HomeAssistantSnapshot) {
        let floorIds = Set(hass.floors.map(\.floorId))
        self.floors = hass.floors.map { floor in
            AreasOverviewFloor(floor: floor, areas: hass.areas.filter { $0.floorId == floor.floorId })
        }
        self.otherAreas = hass.areas.filter { area in
            area.floorId.map { !floorIds.contains($0) } ?? true
        }
        var stats: [String: AreaStats] = [:]
        for area in hass.areas {
            let devices = hass.devices.values.filter { $0.areaId == area.areaId }
            stats[area.areaId] = AreaStats(
                devices: devices.filter { !$0.isService }.count,
                services: devices.filter(\.isService).count,
                entities: hass.entities.values.filter { $0.areaId == area.areaId }.count
            )
        }
        self.stats = stats
    }

    public var isEmpty: Bool {
        floors.isEmpty && otherAreas.isEmpty
    }
}
