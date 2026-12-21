import Foundation

/// What an entity is for beside what its device does (`entity_category`): configuring the device
/// or telling about its health. An entity without one is a control or a sensor.
public enum RegistryEntityCategory: String, CaseIterable, Sendable {
    case config
    case diagnostic
    /// One the server added after this was written.
    case unknown

    /// `nil` for a control or a sensor.
    public init?(value: HADashboardValue?) {
        guard let text = value?.stringValue else {
            return nil
        }
        self = Self(rawValue: text) ?? .unknown
    }
}
