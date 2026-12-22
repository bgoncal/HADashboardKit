import Foundation

/// Who hid an entity (`EntityRegistryEntry.hidden_by`, and the causes the frontend has words for
/// under `config_entry.hidden_by`).
public enum RegistriesEntityHider: String, CaseIterable, Sendable {
    case user
    case integration
    case device
    case unknown

    /// `nil` for an entity nobody hid.
    public init?(value: HADashboardValue?) {
        guard let value, !value.isNull, let text = value.stringValue else {
            return nil
        }
        self = Self(rawValue: text) ?? .unknown
    }
}
