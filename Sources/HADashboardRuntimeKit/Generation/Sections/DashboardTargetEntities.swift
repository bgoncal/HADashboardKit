import Foundation
import HADashboardKit
import HADashboardStrategiesKit

/// The entities a target stands for: the ones it names, and those of its devices, areas, floors and
/// labels, without what it leaves out (`resolveEntityIDs`).
public enum DashboardTargetEntities {
    public static func ids(of target: HADashboardValue, in hass: HomeAssistantSnapshot) -> [String] {
        let included = included(target, in: hass)
        guard let exclude = target["exclude"], !exclude.isNull else {
            return included
        }
        let excluded = Set(self.included(exclude, in: hass))
        return included.filter { !excluded.contains($0) }
    }

    private static func included(_ value: HADashboardValue, in hass: HomeAssistantSnapshot) -> [String] {
        guard let target = HADashboardTarget(value: value) else {
            return []
        }
        let labels = Set(target.labelIds)
        let floors = Set(target.floorIds)
        // Only a device named directly brings its child devices: the server does not pass labels on.
        let direct = Set(target.deviceIds)
        var devices = direct
        var areas = Set(target.areaIds)
        var named = target.entityIds

        for area in hass.areas {
            if !labels.isDisjoint(with: area.labels) || area.floorId.map(floors.contains) == true {
                areas.insert(area.areaId)
            }
        }
        for device in hass.devices.values {
            if !labels.isDisjoint(with: device.labels) || device.parentDeviceId.map(direct.contains) == true {
                devices.insert(device.id)
            }
        }

        let entries = hass.entityIds.compactMap { hass.entities[$0] }
        named += entries.filter { entry in
            if !labels.isDisjoint(with: entry.labels) || entry.areaId.map(areas.contains) == true {
                return true
            }
            guard let deviceId = entry.deviceId else {
                return false
            }
            if devices.contains(deviceId) {
                return true
            }
            // A device only in the area does not bring an entity that has an area of its own.
            return entry.areaId == nil
                && hass.devices[deviceId].flatMap(hass.areaId(of:)).map(areas.contains) == true
        }
        .map(\.entityId)

        var seen: Set<String> = []
        return named.filter { seen.insert($0).inserted }
    }
}
