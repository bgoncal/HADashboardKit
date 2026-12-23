import Foundation

/// A page of the Apps settings, by its address in the frontend (`ha-config-apps.ts`,
/// `ha-config-app-dashboard.ts`), with the query the page reads.
public enum AppsRoute: Equatable, Sendable {
    /// `/config/apps`, `/config/apps/installed`: the installed apps.
    case installed
    /// `/config/apps/available`: the app store.
    case available
    /// `/config/apps/available?repository_url=<url>`: the app store, which offers to add a
    /// repository (what My Home Assistant's links to add one open).
    case addRepository(url: String)
    /// `/config/apps/repositories`: the repositories the store reads.
    case repositories
    /// `/config/apps/registries`: the container registries' credentials.
    case registries
    /// `/config/apps/info`: what apps are, shown by a server that has no Supervisor.
    case info
    /// `/config/app/<slug>[/<tab>][?store=true]`: an app's page, which goes back to the store
    /// when it was opened from it.
    case app(slug: String, tab: AppTab, isFromStore: Bool)
    /// `/config/app/<slug>?repository_url=<url>`: an app's page, which offers to add the repository
    /// the app comes from when the server does not know the app.
    case appOfRepository(slug: String, repositoryURL: String)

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
            case "available": self = Self.repositoryURL(in: query).map(Self.addRepository(url:)) ?? .available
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
        if tab == .info || tab == .unknown, let url = Self.repositoryURL(in: query) {
            self = .appOfRepository(slug: slug, repositoryURL: url)
            return
        }
        // The app's router shows the info for a tab it does not know.
        self = .app(slug: slug, tab: tab == .unknown ? .info : tab, isFromStore: isFromStore)
    }

    /// The address of the route, as the frontend writes it.
    public var address: String {
        switch self {
        case .installed: "\(Self.listPrefix)/installed"
        case .available: "\(Self.listPrefix)/available"
        case let .addRepository(url): "\(Self.listPrefix)/available?\(Self.repositoryQuery(url))"
        case .repositories: "\(Self.listPrefix)/repositories"
        case .registries: "\(Self.listPrefix)/registries"
        case .info: "\(Self.listPrefix)/info"
        case let .app(slug, tab, isFromStore):
            "\(Self.appPrefix)/\(slug)/\(tab.rawValue)\(isFromStore ? "?store=true" : "")"
        case let .appOfRepository(slug, url):
            "\(Self.appPrefix)/\(slug)/\(AppTab.info.rawValue)?\(Self.repositoryQuery(url))"
        }
    }

    private static let repositoryField = "repository_url"

    /// The repository an address names, read as the browser reads a query (`URLSearchParams`).
    private static func repositoryURL(in query: String) -> String? {
        let prefix = repositoryField + "="
        return query.split(separator: "&").first { $0.hasPrefix(prefix) }
            .flatMap { $0.dropFirst(prefix.count).replacingOccurrences(of: "+", with: " ").removingPercentEncoding }
            .flatMap { $0.isEmpty ? nil : $0 }
    }

    private static func repositoryQuery(_ url: String) -> String {
        let allowed = CharacterSet(
            charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_.~"
        )
        return "\(repositoryField)=\(url.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")"
    }

    /// The page the route leads to. On a server without the Supervisor every address of the list's
    /// is the page that says why there are no apps (`beforeRender` of `ha-config-apps.ts`).
    public func resolved(hasSupervisor: Bool) -> AppsRoute {
        switch self {
        case .installed, .available, .addRepository, .repositories, .registries, .info:
            hasSupervisor ? self : .info
        case .app, .appOfRepository:
            self
        }
    }

    /// Whether the kit draws the route's page. Every one but an app's log, which stays the host's
    /// to answer.
    public var hasPage: Bool {
        switch self {
        case .installed, .available, .addRepository, .appOfRepository, .repositories, .registries, .info: true
        // An app's log is the logs page's, for the app (``logsAddress(slug:)``).
        case let .app(_, tab, _): tab != .logs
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
