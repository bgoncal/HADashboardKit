import Foundation

/// Whether the network shares telemetry with the Z-Wave JS organization
/// (`ZWaveJSDataCollectionStatus`).
public struct ZWaveJSDataCollectionStatus: Equatable, Sendable {
    public var isEnabled: Bool
    public var hasOptedIn: Bool

    public init(isEnabled: Bool, hasOptedIn: Bool) {
        self.isEnabled = isEnabled
        self.hasOptedIn = hasOptedIn
    }

    public init(value: HADashboardValue) {
        self.init(isEnabled: value["enabled"]?.boolValue == true, hasOptedIn: value["opted_in"]?.boolValue == true)
    }

    /// What the dashboard writes as on: opted in, or enabled.
    public var isOn: Bool {
        hasOptedIn || isEnabled
    }
}
