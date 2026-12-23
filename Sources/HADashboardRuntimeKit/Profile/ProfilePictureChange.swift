import Foundation

/// What becomes of the user's picture when they save their profile.
public enum ProfilePictureChange: Equatable, Sendable {
    /// Not sent: an administrator may have set one the user cannot set themselves.
    case unchanged
    case cleared
    case set(String)
}
