import Foundation

/// What an integration is, as its manifest says: `integration_type`.
public enum IntegrationType: String, CaseIterable, Sendable {
    case device
    case entity
    case hardware
    case helper
    case hub
    case service
    case system
    case virtual
    case unknown
}
