import Foundation

/// The frontend addresses the dashboards slice draws a page for: the dashboards' settings and
/// their resources, the energy configuration, the profile's pages, and a My link on its way to
/// its page.
public enum DashboardsRoute: Hashable, Sendable {
    /// `/config/lovelace/dashboards`, and `/config/lovelace` which the frontend sends there.
    case dashboards
    /// `/config/lovelace/resources`.
    case resources
    /// `/config/energy`, a tab of it, or the editor of one of its items.
    case energy(EnergyConfigRoute)
    /// `/profile` and its pages.
    case profile(ProfileSection)
    /// `/_my_redirect/<key>?…`: resolved against the server before anything is drawn.
    case myLink(MyLink)

    /// Reads an address, in any of the spellings the frontend takes for it
    /// (``FrontendAddressResolver``). The query a page reads is kept by the page's own route where
    /// it has one. `nil` for an address that is another slice's or nobody's.
    public init?(address: String) {
        if let link = MyLink(address: address) {
            self = .myLink(link)
            return
        }
        let resolved = FrontendAddressResolver.resolve(address)
        let end = resolved.firstIndex { $0 == "?" || $0 == "#" } ?? resolved.endIndex
        let path = String(resolved[..<end])
        switch path {
        case Self.dashboardsAddress:
            self = .dashboards
        case Self.resourcesAddress:
            self = .resources
        default:
            if let energy = EnergyConfigRoute(address: path) {
                self = .energy(energy)
            } else if let section = ProfileSection(address: path) {
                self = .profile(section)
            } else {
                return nil
            }
        }
    }

    /// The canonical address of the page.
    public var address: String {
        switch self {
        case .dashboards: Self.dashboardsAddress
        case .resources: Self.resourcesAddress
        case let .energy(route): route.address
        case let .profile(section): section.address
        case let .myLink(link):
            "/" + MyLink.panel + "/" + link.key + (link.query.isEmpty ? "" : "?" + MyLinkQuery.string(
                link.query.sorted { $0.key < $1.key }.map { (name: $0.key, value: $0.value) }
            ))
        }
    }

    public static let dashboardsAddress = "/config/lovelace/dashboards"
    public static let resourcesAddress = "/config/lovelace/resources"

    /// Whether only administrators are shown the page: the settings are theirs.
    public var requiresAdmin: Bool {
        switch self {
        case .dashboards, .resources, .energy: true
        case .profile, .myLink: false
        }
    }
}
