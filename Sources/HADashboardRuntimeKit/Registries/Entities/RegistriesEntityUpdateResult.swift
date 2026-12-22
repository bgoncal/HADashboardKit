import Foundation

/// What `config/entity_registry/update` answers (`UpdateEntityRegistryEntryResult`): the entry as
/// it now is, and what enabling an entity takes before it shows.
public struct RegistriesEntityUpdateResult: Equatable, Sendable {
    public let entry: RegistriesEntityEntry?
    /// The seconds until the enabled entity is added (`reload_delay`).
    public let reloadDelay: Int?
    /// Whether the entity is only added once Home Assistant restarted (`require_restart`).
    public let requiresRestart: Bool

    public init(entry: RegistriesEntityEntry? = nil, reloadDelay: Int? = nil, requiresRestart: Bool = false) {
        self.entry = entry
        self.reloadDelay = reloadDelay
        self.requiresRestart = requiresRestart
    }

    public init(value: HADashboardValue) {
        self.init(
            entry: value["entity_entry"].flatMap(RegistriesEntityEntry.init(value:)),
            reloadDelay: value["reload_delay"]?.intValue,
            requiresRestart: value["require_restart"]?.boolValue == true
        )
    }

    /// What the frontend says once the change is saved, each in an alert of its own: that a
    /// restart is needed first, then when the entity will be there.
    public func notices(_ strings: RegistriesEntityStrings) -> [String] {
        var notices: [String] = []
        if requiresRestart {
            notices.append(strings.enabledRestartConfirm)
        }
        if let reloadDelay, reloadDelay != 0 {
            notices.append(strings.enabledDelayConfirm(reloadDelay))
        }
        return notices
    }
}
