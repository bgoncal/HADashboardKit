import Foundation

/// The pages of the frontend's profile (`ha-panel-profile`), by the last part of their address:
/// `/profile/dashboard`, `/profile/preferences`…
public enum ProfileSection: String, CaseIterable, Hashable, Sendable {
    /// The first page: who is signed in, and the ways to the other pages.
    case dashboard
    /// Theme, dashboard, sidebar.
    case preferences
    /// Language and how numbers, dates and times are written.
    case localization
    /// Settings of the browser the frontend runs in, which a native app has none of.
    case browser
    /// Password, multi-factor authentication, sessions and tokens.
    case security
    case unknown

    /// The address `/profile/general` is this package's own older spelling of the first page.
    public static let generalAlias = "general"

    /// The page an address opens: the first page for `/profile`, `nil` when the address is not
    /// the profile's.
    public init?(address: String) {
        let end = address.firstIndex { $0 == "?" || $0 == "#" } ?? address.endIndex
        let parts = address[..<end].split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard parts.first == ProfileTab.panel else {
            return nil
        }
        guard parts.count > 1 else {
            self = .dashboard
            return
        }
        self = parts[1] == Self.generalAlias ? .dashboard : Self(rawValue: parts[1]) ?? .unknown
    }

    /// The page's address on the server.
    public var address: String {
        "/" + ProfileTab.panel + "/" + (self == .unknown ? Self.dashboard : self).rawValue
    }

    /// The tab of this package's profile page that holds what the page shows: everything but
    /// security is on its general tab.
    public var tab: ProfileTab {
        self == .security ? .security : .general
    }

    /// Whether a native app has anything to show for the page.
    public var isBrowserOnly: Bool {
        self == .browser
    }
}
