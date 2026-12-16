import Foundation

/// A row that opens a link: the frontend's `WeblinkConfig`.
public struct HADashboardWeblinkRow: Equatable, Sendable {
    /// `nil` shows the address itself.
    public let name: String?
    public let icon: String?
    public let url: String
    public let opensInNewTab: Bool
    /// Whether the link is to be saved rather than opened.
    public let isDownload: Bool

    init?(value: HADashboardValue) {
        guard let url = value["url"]?.stringValue else {
            return nil
        }
        self.url = url
        self.name = value["name"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.opensInNewTab = value["new_tab"]?.boolValue ?? false
        self.isDownload = value["download"]?.boolValue ?? false
    }
}
