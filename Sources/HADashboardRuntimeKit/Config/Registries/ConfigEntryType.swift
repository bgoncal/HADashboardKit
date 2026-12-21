import Foundation

/// What kind of integration a config entry belongs to, as `config_entries/get` filters them.
public enum ConfigEntryType: String, CaseIterable, Sendable {
    case device
    case hub
    case service
    case hardware
    case helper
}
