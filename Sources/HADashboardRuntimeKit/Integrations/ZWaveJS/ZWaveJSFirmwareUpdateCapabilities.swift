import Foundation

/// Whether and how a device's firmware can be updated (`ZWaveJSNodeFirmwareUpdateCapabilities`).
public struct ZWaveJSFirmwareUpdateCapabilities: Equatable, Sendable {
    public var isUpgradable: Bool
    /// The chips a firmware can be sent to: 0 for the Z-Wave chip, 1 and up for others.
    public var firmwareTargets: [Int]
    public var continuesToFunction: Bool?
    public var supportsActivation: Bool?

    public init(
        isUpgradable: Bool,
        firmwareTargets: [Int] = [],
        continuesToFunction: Bool? = nil,
        supportsActivation: Bool? = nil
    ) {
        self.isUpgradable = isUpgradable
        self.firmwareTargets = firmwareTargets
        self.continuesToFunction = continuesToFunction
        self.supportsActivation = supportsActivation
    }

    public init(value: HADashboardValue) {
        self.init(
            isUpgradable: value["firmware_upgradable"]?.boolValue == true,
            firmwareTargets: value["firmware_targets"]?.arrayValue?.compactMap(\.intValue) ?? [],
            continuesToFunction: value["continues_to_function"]?.boolValue,
            supportsActivation: value["supports_activation"]?.boolValue
        )
    }
}
