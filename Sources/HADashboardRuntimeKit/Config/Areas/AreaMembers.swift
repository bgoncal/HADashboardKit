import Foundation

/// What an area's page lists (`ha-config-area-page`): its devices, the entities linked to it
/// directly, and its automations, scenes and scripts, those assigned to it apart from those that
/// only target it.
public struct AreaMembers: Equatable {
    /// The devices in the area, by name.
    public let devices: [ConfigDevice]
    /// The entities placed in the area themselves, other than automations, scenes and scripts.
    public let entities: [ConfigEntity]
    /// The automations, scenes and scripts in the area, themselves or through their device, by
    /// domain.
    public let assigned: [Domain: [String]]
    /// The automations, scenes and scripts that act on the area without being in it, by domain.
    public let targeting: [Domain: [String]]

    /// The domains that are listed on their own, in the order the page lists them.
    public static let automationDomains: [Domain] = [.automation, .scene, .script]

    /// - Parameters:
    ///   - related: what `search/related` says the area has to do with.
    ///   - name: what to call a device, to sort them.
    public init(
        areaId: String,
        devices: [ConfigDevice],
        entities: [ConfigEntity],
        related: RelatedItems,
        name: (ConfigDevice) -> String
    ) {
        let inArea = devices.filter { $0.areaId == areaId }
        let deviceIds = Set(inArea.map(\.id))
        self.devices = inArea.sorted { name($0).localizedStandardCompare(name($1)) == .orderedAscending }
        var direct: [ConfigEntity] = []
        var indirect: [ConfigEntity] = []
        for entity in entities {
            if let entityArea = entity.areaId {
                if entityArea == areaId {
                    direct.append(entity)
                }
            } else if let deviceId = entity.deviceId, deviceIds.contains(deviceId) {
                indirect.append(entity)
            }
        }
        let automationDomains = Set(Self.automationDomains.map(\.rawValue))
        self.entities = direct.filter { !automationDomains.contains($0.domain) }
        var assigned: [Domain: [String]] = [:]
        var targeting: [Domain: [String]] = [:]
        for domain in Self.automationDomains {
            let mine = (direct + indirect).filter { $0.domain == domain.rawValue }.map(\.entityId)
            assigned[domain] = mine
            let type: RelatedItemType = switch domain {
            case .scene: .scene
            case .script: .script
            default: .automation
            }
            targeting[domain] = related[type].filter { !mine.contains($0) }
        }
        self.assigned = assigned
        self.targeting = targeting
    }
}
