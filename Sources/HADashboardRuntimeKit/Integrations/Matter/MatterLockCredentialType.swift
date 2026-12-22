import Foundation

/// A kind of credential a lock takes (`MatterLockCredentialType`, and the Aliro ones the server
/// names beside them).
public enum MatterLockCredentialType: String, CaseIterable, Sendable {
    case pin
    case rfid
    case fingerprint
    case fingerVein = "finger_vein"
    case face
    case aliroCredential = "aliro_credential"
    case aliroEvictable = "aliro_evictable"
    case aliroNonEvictable = "aliro_non_evictable"
    /// A kind this version does not know.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
