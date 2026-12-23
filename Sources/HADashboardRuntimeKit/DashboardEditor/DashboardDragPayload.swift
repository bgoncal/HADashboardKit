import Foundation

/// What is dragged when something of a dashboard being edited is: its address, as text, with the
/// editor it is dragged in and how often that one was edited. Text dropped from anywhere else, and a
/// drag that began before an edit moved things, are not read as one.
public struct DashboardDragPayload: Equatable, Sendable {
    public let path: DashboardConfigPath
    /// What tells the editor and its state apart from any other.
    public let token: String

    private static let prefix = "home-assistant-dashboard"

    public init(path: DashboardConfigPath, token: String) {
        self.path = path
        self.token = token
    }

    /// The payload in a text, when it is one of this editor's as it is now.
    public init?(string: String, token: String) {
        let parts = string.split(separator: "|", maxSplits: 2, omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 3, parts[0] == Self.prefix, parts[1] == token, !parts[2].isEmpty else {
            return nil
        }
        self.init(path: DashboardConfigPath(string: parts[2]), token: token)
    }

    public var string: String {
        [Self.prefix, token, path.description].joined(separator: "|")
    }
}
