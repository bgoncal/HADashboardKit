import Foundation

/// What a device is in the Zigbee network (`ZHADeviceType`).
public enum ZHADeviceType: String, CaseIterable, Sendable {
    case coordinator = "Coordinator"
    case router = "Router"
    case endDevice = "EndDevice"
    case greenPower = "GreenPower"
    /// The server's own "unknown", and any type this version does not know.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
