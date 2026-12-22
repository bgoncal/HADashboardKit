import Foundation

/// Whether SmartStart waits for a provisioned device (`ProvisioningEntryStatus`).
public enum ZWaveJSProvisioningEntryStatus: Int, CaseIterable, Sendable {
    case active = 0
    case inactive = 1
    /// A value this version does not know.
    case unknown = -1

    /// The case a number the server sent stands for; ``unknown`` for one that stands for none.
    public init(number: Int?) {
        self = number.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The case a value the server sent stands for.
    public init(value: HADashboardValue?) {
        self.init(number: value?.intValue)
    }
}
