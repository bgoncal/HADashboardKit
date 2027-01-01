import Foundation

/// A page of the Marketplace, by its address in the frontend (`ha-marketplace-router.ts`,
/// `ha-marketplace-my-redirect.ts`).
public enum MarketplaceRoute: Equatable, Sendable {
    /// `/marketplace/discover`.
    case discover
    /// `/marketplace/browse`, where `/marketplace` leads too, with what the address says to show.
    case browse(MarketplaceBrowseLink?)
    /// `/marketplace/installed`.
    case installed(MarketplaceBrowseLink?)
    /// `/marketplace/repository/<id>`.
    case repository(id: String)
    /// `/marketplace/repository?owner=<owner>&repository=<name>[&category=<type>]`: a repository by
    /// its name on GitHub, which My Home Assistant's links open. One the Marketplace does not have
    /// can be added when the link says what type it is.
    case linkedRepository(fullName: String, type: MarketplaceRepositoryType?)
    /// `/marketplace/repository`, which names none.
    case missingRepository
    /// `/marketplace/repositories`: what was added from a link.
    case customRepositories
    /// `/marketplace/_my_redirect/<name>` with a name the Marketplace has no page for.
    case unsupportedRedirect
    /// `/marketplace/_my_redirect/<name>` without the repository it needs.
    case incompleteRedirect

    private static let prefix = "/marketplace"

    /// The pages of the panel's router.
    private enum Page: String {
        case discover, browse, installed, repository, repositories
        case redirect = "_my_redirect"
    }

    /// The names of the redirects, from before the Marketplace was part of Home Assistant and since
    /// (`REDIRECTS`).
    private enum Redirect: String {
        case hacsRepository = "hacs_repository"
        case marketplaceRepository = "marketplace_repository"
    }

    /// The parameters of a link to a repository.
    private enum Field: String {
        case owner, repository, category
    }

    /// The route of an address of the frontend, `nil` for an address of another part of it.
    public init?(address: String) {
        let parts = address.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        let path = String(parts.first ?? "")
        guard path == Self.prefix || path.hasPrefix(Self.prefix + "/") else {
            return nil
        }
        let query = parts.count > 1 ? String(parts[1]) : ""
        let tail = path.dropFirst(Self.prefix.count).split(separator: "/").map(String.init)

        // The frontend's router shows its default page for a page it does not know.
        switch tail.first.flatMap(Page.init(rawValue:)) ?? .browse {
        case .discover:
            self = .discover
        case .browse:
            self = .browse(MarketplaceBrowseLink(query: query))
        case .installed:
            self = .installed(MarketplaceBrowseLink(query: query))
        case .repositories:
            self = .customRepositories
        case .repository:
            let id = tail.count > 1 ? tail[1].removingPercentEncoding ?? tail[1] : nil
            self = id.map(Self.repository(id:)) ?? Self.linkedRepository(query: query) ?? .missingRepository
        case .redirect:
            guard tail.count > 1, Redirect(rawValue: tail[1]) != nil else {
                self = .unsupportedRedirect
                return
            }
            self = Self.linkedRepository(query: query) ?? .incompleteRedirect
        }
    }

    private static func linkedRepository(query: String) -> MarketplaceRoute? {
        let parameters = MyLinkQuery.parse(query)
        guard let owner = parameters[Field.owner.rawValue], !owner.isEmpty,
              let name = parameters[Field.repository.rawValue], !name.isEmpty else {
            return nil
        }
        let type = MarketplaceRepositoryType(parameters[Field.category.rawValue])
        return .linkedRepository(fullName: "\(owner)/\(name)", type: type == .unknown ? nil : type)
    }

    /// The address of the route, as the frontend writes it.
    public var address: String {
        switch self {
        case .discover: Self.path(.discover)
        case let .browse(link): Self.path(.browse) + Self.suffix(link?.query)
        case let .installed(link): Self.path(.installed) + Self.suffix(link?.query)
        case let .repository(id):
            "\(Self.path(.repository))/\(id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id)"
        case let .linkedRepository(fullName, type):
            Self.path(.repository) + Self.suffix(Self.query(fullName: fullName, type: type))
        case .missingRepository: Self.path(.repository)
        case .customRepositories: Self.path(.repositories)
        case .unsupportedRedirect: Self.path(.redirect)
        case .incompleteRedirect: "\(Self.path(.redirect))/\(Redirect.marketplaceRepository.rawValue)"
        }
    }

    private static func path(_ page: Page) -> String {
        "\(prefix)/\(page.rawValue)"
    }

    private static func suffix(_ query: String?) -> String {
        query.flatMap { $0.isEmpty ? nil : "?" + $0 } ?? ""
    }

    private static func query(fullName: String, type: MarketplaceRepositoryType?) -> String {
        let parts = fullName.split(separator: "/", maxSplits: 1).map(String.init)
        var fields: [(name: String, value: String)] = [
            (Field.owner.rawValue, parts.first ?? ""), (Field.repository.rawValue, parts.dropFirst().first ?? ""),
        ]
        if let type {
            fields.append((Field.category.rawValue, type.rawValue))
        }
        return MyLinkQuery.string(fields)
    }

    /// The tab of the dashboard the route opens, `nil` for the other pages.
    public var tab: MarketplaceTab? {
        switch self {
        case .discover: .discover
        case .browse: .browse
        case .installed: .installed
        case .repository, .linkedRepository, .missingRepository, .customRepositories, .unsupportedRedirect,
             .incompleteRedirect: nil
        }
    }

    /// What the address says to show on the dashboard.
    public var browseLink: MarketplaceBrowseLink? {
        switch self {
        case let .browse(link), let .installed(link): link
        case .discover, .repository, .linkedRepository, .missingRepository, .customRepositories,
             .unsupportedRedirect, .incompleteRedirect: nil
        }
    }
}
