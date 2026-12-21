import Foundation

/// What disabled an entry of the device or entity registry (`disabled_by`).
public enum RegistryDisabler: String, CaseIterable, Sendable {
    case user
    case integration
    case configEntry = "config_entry"
    case device
    case hass
    /// One the server added after this was written.
    case unknown

    /// `nil` when nothing disabled the entry.
    public init?(value: HADashboardValue?) {
        guard let text = value?.stringValue else {
            return nil
        }
        self = Self(rawValue: text) ?? .unknown
    }
}
