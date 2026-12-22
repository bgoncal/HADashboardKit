import Foundation

/// What the entity settings warn of above the form when the entity has no state
/// (`entity-registry-settings`).
public enum RegistriesEntityStatus: Equatable, Sendable {
    /// The entity's device is disabled.
    case deviceDisabled
    /// The entity is disabled; the user can enable it from the warning when they or its
    /// integration disabled it.
    case disabled(canEnable: Bool)
    case unavailable
}
