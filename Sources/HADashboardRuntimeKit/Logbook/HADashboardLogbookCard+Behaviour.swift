import HADashboardKit
import HADashboardStrategiesKit

public extension HADashboardLogbookCard {
    /// The entities the card follows: the ones it names, and those of the devices, areas, floors
    /// and labels it is aimed at.
    func followedEntities(in hass: HomeAssistantSnapshot) -> [String] {
        target.map { DashboardTargetEntities.ids(of: $0.raw, in: hass) } ?? entities
    }

    /// How much of where an entity is the card says: what its configuration asks for, else the
    /// least that tells the card's entities apart (`_getAutoNameDetail`).
    func shownNameDetail(in hass: HomeAssistantSnapshot) -> HADashboardLogbookNameDetail {
        if let nameDetail, nameDetail != .auto, nameDetail != .unknown {
            return nameDetail
        }
        let entities = followedEntities(in: hass)
        guard entities.count > 1 else {
            return .none
        }
        let places = entities.map { hass.context(of: $0) }
        // An entity without a device or an area shares it with no other.
        if let device = places[0].device?.id, places.allSatisfy({ $0.device?.id == device }) {
            return .entity
        }
        if let area = places[0].area?.areaId, places.allSatisfy({ $0.area?.areaId == area }) {
            return .device
        }
        return .area
    }

    /// Whether the card shows one of the server's entries: any, unless it only follows certain
    /// states.
    func shows(_ entry: HADashboardValue) -> Bool {
        guard let stateFilter, !stateFilter.isEmpty else {
            return true
        }
        return entry["state"]?.stringValue.map(stateFilter.contains) == true
    }
}
