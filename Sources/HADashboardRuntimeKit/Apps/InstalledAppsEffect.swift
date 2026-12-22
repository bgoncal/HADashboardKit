import Foundation

/// What the list of installed apps has to ask the server after an event.
public enum InstalledAppsEffect: Equatable, Sendable {
    case none
    /// Read the list again.
    case reload
    /// Read the info of an app that is being installed, to list it while it is.
    case readInstalling(slug: String)
}
