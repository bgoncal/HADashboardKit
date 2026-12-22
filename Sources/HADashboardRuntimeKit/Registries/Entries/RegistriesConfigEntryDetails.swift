import Foundation

/// An integration's entry with everything its menu is decided on (`ConfigEntry` of
/// `src/data/config_entries.ts`), beyond what ``ConfigEntry`` keeps for the lists.
public struct RegistriesConfigEntryDetails: Identifiable, Equatable, Sendable {
    public let entry: ConfigEntry
    /// What disabled the entry: only the user can (`disabled_by: "user" | null`).
    public let disabledBy: RegistryDisabler?
    public let supportsUnload: Bool
    public let supportsReconfigure: Bool
    /// Whether the integration lets go of a device the user removes.
    public let supportsRemoveDevice: Bool
    /// The kinds of sub-entries the integration takes, sorted.
    public let supportedSubentryTypes: [String]
    public let subentryCount: Int
    /// `pref_disable_new_entities`.
    public let disablesNewEntities: Bool
    /// `pref_disable_polling`.
    public let disablesPolling: Bool

    public var id: String {
        entry.entryId
    }

    public init(
        entry: ConfigEntry,
        disabledBy: RegistryDisabler? = nil,
        supportsUnload: Bool = false,
        supportsReconfigure: Bool = false,
        supportsRemoveDevice: Bool = false,
        supportedSubentryTypes: [String] = [],
        subentryCount: Int = 0,
        disablesNewEntities: Bool = false,
        disablesPolling: Bool = false
    ) {
        self.entry = entry
        self.disabledBy = disabledBy
        self.supportsUnload = supportsUnload
        self.supportsReconfigure = supportsReconfigure
        self.supportsRemoveDevice = supportsRemoveDevice
        self.supportedSubentryTypes = supportedSubentryTypes
        self.subentryCount = subentryCount
        self.disablesNewEntities = disablesNewEntities
        self.disablesPolling = disablesPolling
    }

    /// Reads an entry as `config_entries/get` lists it, or the reply to `config_entries/get_single`
    /// and `config_entries/update`, which hold it under `config_entry`.
    public init?(value: HADashboardValue) {
        let value = value["config_entry"] ?? value
        guard let entry = ConfigEntry(value: value) else {
            return nil
        }
        self.init(
            entry: entry,
            disabledBy: RegistryDisabler(value: value["disabled_by"]),
            supportsUnload: value["supports_unload"]?.boolValue ?? false,
            supportsReconfigure: value["supports_reconfigure"]?.boolValue ?? false,
            supportsRemoveDevice: value["supports_remove_device"]?.boolValue ?? false,
            supportedSubentryTypes: (value["supported_subentry_types"]?.objectValue ?? [:]).keys.sorted(),
            subentryCount: value["num_subentries"]?.intValue ?? 0,
            disablesNewEntities: value["pref_disable_new_entities"]?.boolValue ?? false,
            disablesPolling: value["pref_disable_polling"]?.boolValue ?? false
        )
    }

    /// Reads the reply to `config_entries/get`.
    public static func list(from value: HADashboardValue) -> [RegistriesConfigEntryDetails] {
        (value.arrayValue ?? []).compactMap(RegistriesConfigEntryDetails.init(value:))
    }

    /// Whether the server says Home Assistant has to restart for what was asked to be done
    /// (`require_restart` of the replies to reloading, enabling, disabling, deleting and updating).
    public static func requiresRestart(_ answer: HADashboardValue) -> Bool {
        answer["require_restart"]?.boolValue ?? false
    }

    /// `source: "system"`: an entry Home Assistant made itself, which is neither reloaded,
    /// reconfigured, disabled nor deleted by hand.
    public var isSystem: Bool {
        entry.source == "system"
    }

    /// `RECOVERABLE_STATES`: the states an entry can be reloaded from.
    public var isRecoverable: Bool {
        [.notLoaded, .loaded, .setupError, .setupRetry].contains(entry.state)
    }
}
