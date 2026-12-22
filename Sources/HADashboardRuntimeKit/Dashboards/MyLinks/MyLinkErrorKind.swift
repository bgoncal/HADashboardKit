import Foundation

/// Why a My link leads nowhere, by the word the frontend keeps for it (`_error` of
/// `ha-panel-my`), which is also the end of the key of what it says (`ui.panel.my.*`).
public enum MyLinkErrorKind: String, CaseIterable, Sendable {
    /// The frontend has no such redirect.
    case notSupported = "not_supported"
    /// The integration the page belongs to is not set up.
    case noComponent = "no_component"
    /// The page needs the Supervisor, and the server runs none.
    case noSupervisor = "no_supervisor"
    /// The link opens the companion app's settings, and there is no app.
    case notApp = "not_app"
    /// A parameter is missing or is not what it has to be.
    case urlError = "url_error"
    case unknown
}
