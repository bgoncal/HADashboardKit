import HADashboardKit

/// What an area's controls can be: the kinds of entities it has something to control of, and those
/// entities themselves (`ha-area-controls-picker`).
@MainActor
public struct DashboardAreaControlChoices {
    public let domains: [AreaControlDomain]
    public let entityIds: [String]

    public init(areaId: String, excluding excluded: [String]?, context: DashboardContext) {
        let inArea = AreaControls.entityIds(inArea: areaId, hass: context.hass, excluding: excluded)
        var domains: [AreaControlDomain] = []
        var entityIds: [String] = []
        for domain in AreaControlDomain.allCases {
            let controlled = AreaControls.entityIds(
                inArea, for: domain, hass: context.hass, state: context.states.entity
            )
            if !controlled.isEmpty {
                domains.append(domain)
                entityIds += controlled.filter { !entityIds.contains($0) }
            }
        }
        self.domains = domains
        self.entityIds = entityIds
    }
}
