import Foundation

/// A page of the Apps settings, by its address in the frontend (`ha-config-apps.ts`,
/// `ha-config-app-dashboard.ts`), with the query the page reads.
public enum AppsRoute: Equatable, Sendable {
    /// `/config/apps`, `/config/apps/installed`: the installed apps.
    case installed
    /// `/config/apps/available`: the app store.
    case available
    /// `/config/apps/repositories`: the repositories the store reads.
    case repositories
    /// `/config/apps/registries`: the container registries' credentials.
    case registries
    /// `/config/apps/info`: what apps are, shown by a server that has no Supervisor.
    case info
    /// `/config/app/<slug>[/<tab>][?store=true]`: an app's page, which goes back to the store
    /// when it was opened from it.
    case app(slug: String, tab: AppTab, isFromStore: Bool)

    private static let listPrefix = "/config/apps"
    private static let appPrefix = "/config/app"

    /// The route of an address of the frontend. `nil` for an address of another part of it, and
    /// for an app's address that names no app.
    public init?(address: String) {
        let parts = address.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        var path = String(parts.first ?? "")
        while path.count > 1, path.hasSuffix("/") {
            path.removeLast()
        }
        let query = parts.count > 1 ? String(parts[1]) : ""

        if path == Self.listPrefix || path.hasPrefix(Self.listPrefix + "/") {
            switch path.dropFirst(Self.listPrefix.count).split(separator: "/").first.map(String.init) {
            case "available": self = .available
            case "repositories": self = .repositories
            case "registries": self = .registries
            case "info": self = .info
            // The frontend's router shows its default page for a page it does not know.
            default: self = .installed
            }
            return
        }
        guard path.hasPrefix(Self.appPrefix + "/") else {
            return nil
        }
        let tail = path.dropFirst(Self.appPrefix.count).split(separator: "/").map(String.init)
        guard let slug = tail.first, !slug.isEmpty else {
            return nil
        }
        let tab = tail.count > 1 ? AppTab(rawValue: tail[1]) ?? .unknown : .info
        let isFromStore = query.split(separator: "&").contains { $0 == "store=true" }
        // The app's router shows the info for a tab it does not know.
        self = .app(slug: slug, tab: tab == .unknown ? .info : tab, isFromStore: isFromStore)
    }

    /// The address of the route, as the frontend writes it.
    public var address: String {
        switch self {
        case .installed: "\(Self.listPrefix)/installed"
        case .available: "\(Self.listPrefix)/available"
        case .repositories: "\(Self.listPrefix)/repositories"
        case .registries: "\(Self.listPrefix)/registries"
        case .info: "\(Self.listPrefix)/info"
        case let .app(slug, tab, isFromStore):
            "\(Self.appPrefix)/\(slug)/\(tab.rawValue)\(isFromStore ? "?store=true" : "")"
        }
    }

    /// Whether the kit draws the route's page. The addresses of the pages that are not drawn yet
    /// are read all the same, so that what leads to them is one known place; they stay the host's
    /// to answer.
    public var hasPage: Bool {
        switch self {
        case .installed, .available: true
        // An app's log is the logs page's, for the app (``logsAddress(slug:)``).
        case let .app(_, tab, _): tab != .logs
        case .repositories, .registries, .info: false
        }
    }

    /// Where an app's log is read: the system's logs page, which the frontend's tab is too
    /// (`error-log-card` with the app as its `provider`).
    public static func logsAddress(slug: String) -> String {
        "/config/logs?provider=\(slug)"
    }

    /// Where an app's own interface is shown, through the server (`/app/<slug>`): a web page the
    /// host frames, never one of the kit's.
    public static func interfaceAddress(slug: String) -> String {
        "/app/\(slug)"
    }
}
