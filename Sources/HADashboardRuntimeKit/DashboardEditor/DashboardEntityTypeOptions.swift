import Foundation

/// The kinds of entities there are to fill a section with (`ha-entity-type-picker`): the domains in
/// use, each with the device classes of its entities under it.
@MainActor
public struct DashboardEntityTypeOptions {
    /// The domains whose entities are told apart by device class (`DOMAIN_DEVICE_CLASSES`).
    private static let classified: Set<Domain> = [
        .binarySensor, .button, .cover, .event, .humidifier, .mediaPlayer, .number, .sensor, .switch, .update, .valve,
    ]

    /// Every kind in use, by name, a domain before its device classes.
    public let types: [DashboardEntityType]

    public init(context: DashboardContext) {
        let hass = context.hass
        var classes: [String: Set<String>] = [:]
        for entityId in hass.entityIds {
            let domain = DashboardEntityState.domain(of: entityId)
            var known = classes[domain] ?? []
            if Domain(rawValue: domain).map(Self.classified.contains) ?? false,
               let deviceClass = hass.states[entityId]?.deviceClass, !deviceClass.isEmpty {
                known.insert(deviceClass)
            }
            classes[domain] = known
        }
        let names = DashboardEntityTypeNames(context: context)
        func sorted(_ types: [DashboardEntityType]) -> [DashboardEntityType] {
            types.map { (type: $0, name: names.name($0)) }
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
                .map(\.type)
        }
        types = sorted(classes.keys.map { DashboardEntityType(domain: $0) }).flatMap { domain in
            [domain] + sorted((classes[domain.domain] ?? []).map {
                DashboardEntityType(domain: domain.domain, deviceClass: $0)
            })
        }
    }

    /// The kinds that can still be picked: a domain that is stands for all its device classes.
    public func offered(beside picked: [DashboardEntityType]) -> [DashboardEntityType] {
        types.filter { type in
            !picked.contains { $0 == type || $0.deviceClass == nil && $0.domain == type.domain }
        }
    }

    /// The picked kinds without the device classes of a domain that was picked too.
    public nonisolated static func reduced(_ picked: [DashboardEntityType]) -> [DashboardEntityType] {
        picked.filter { type in
            type.deviceClass == nil || !picked.contains(DashboardEntityType(domain: type.domain))
        }
    }
}
