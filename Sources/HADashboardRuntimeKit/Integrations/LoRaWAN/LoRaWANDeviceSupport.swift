import Foundation

/// Whether an integration makes a device out of what a LoRaWAN device sends
/// (`LoRaWANDevice.support`), and why not.
public enum LoRaWANDeviceSupport: String, CaseIterable, Sendable {
    case supported
    case missingIdentity = "missing_identity"
    case integrationNotConfigured = "integration_not_configured"
    case unsupportedModel = "unsupported_model"
    /// An answer this version does not know, which it says nothing about.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
