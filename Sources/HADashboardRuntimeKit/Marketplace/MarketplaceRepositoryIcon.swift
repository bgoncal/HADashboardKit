import Foundation

/// The icon of a repository: an integration's brand, or its type's icon (`repository-icon.ts`).
public enum MarketplaceRepositoryIcon: Equatable, Sendable {
    /// The logo the Marketplace serves for an integration's domain.
    case brand(domain: String)
    /// A Material Design icon.
    case icon(name: String)

    public init(_ repository: MarketplaceRepository) {
        self = repository.integrationDomain.map(MarketplaceRepositoryIcon.brand(domain:))
            ?? .icon(name: repository.type.iconName)
    }

    /// Where the server has the picture (`marketplaceBrandsUrl`), `nil` for an icon. A signed-in
    /// request needs no token.
    public func serverPath(isDark: Bool) -> String? {
        switch self {
        case let .brand(domain):
            Self.brandPath(domain: domain, isDark: isDark)
        case .icon:
            nil
        }
    }

    public static func brandPath(domain: String, isDark: Bool) -> String {
        "/api/brands/marketplace/\(domain)/\(isDark ? "dark_" : "")icon.png"
    }
}
