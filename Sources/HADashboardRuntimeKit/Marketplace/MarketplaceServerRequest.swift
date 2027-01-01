import Foundation

/// What the Marketplace's pages read from the server or ask it to do, one case per command, as the
/// frontend does (`src/data/marketplace/websocket.ts`, `repository.ts`).
public enum MarketplaceServerRequest: Equatable, Sendable {
    // MARK: The Marketplace

    /// `marketplace/info` (`fetchMarketplaceInfo`).
    case info
    /// `marketplace/warning/accept` (`acceptMarketplaceWarning`).
    case acceptWarning
    /// `marketplace/github/connect`: starts the flow that connects a GitHub account, whose
    /// `flow_id` it answers with (`connectMarketplaceGitHub`).
    case connectGitHub

    // MARK: Repositories

    /// `marketplace/repositories/list` (`fetchMarketplaceRepositories`).
    case repositories
    /// `marketplace/repositories/detect` with `repository`, an address: the types it can be added as
    /// (`detectMarketplaceRepository`).
    case detect(address: String)
    /// `marketplace/repositories/add` with `repository`, an address or a name, and `category`
    /// (`addMarketplaceRepository`).
    case add(address: String, type: MarketplaceRepositoryType)
    /// `marketplace/repositories/remove`: takes a custom repository off the list
    /// (`removeMarketplaceRepository`).
    case remove(id: String)
    /// `marketplace/repositories/clear_new` with `categories` (`dismissNewMarketplaceRepositories`).
    case dismissNew(types: [MarketplaceRepositoryType])
    /// `marketplace/repositories/clear_new` with `repository` (`dismissNewMarketplaceRepository`).
    case dismissNewRepository(id: String)

    // MARK: A repository

    /// `marketplace/repository/info` with `repository_id` (`fetchMarketplaceRepository`).
    case repository(id: String)
    /// `marketplace/repository/releases` with `repository_id` (`fetchMarketplaceRepositoryReleases`).
    case releases(id: String)
    /// `marketplace/repository/install` with `version`, and `confirm_replace_built_in` only once
    /// someone accepted that it replaces a built-in integration (`installMarketplaceRepository`).
    case install(id: String, version: String?, confirmsReplacingBuiltIn: Bool)
    /// `marketplace/repository/uninstall`: removes the installed files, the repository stays on the
    /// list (`uninstallMarketplaceRepository`).
    case uninstall(id: String)
    /// `marketplace/repository/beta` with `show_beta` (`setMarketplaceRepositoryBeta`).
    case setPreReleases(id: String, isIncluded: Bool)
    /// `marketplace/repository/refresh`: reads the repository from GitHub again
    /// (`refreshMarketplaceRepository`).
    case refresh(id: String)

    /// The WebSocket message.
    public var webSocketMessage: HADashboardValue {
        switch self {
        case .info:
            Self.message("marketplace/info")
        case .acceptWarning:
            Self.message("marketplace/warning/accept")
        case .connectGitHub:
            Self.message("marketplace/github/connect")
        case .repositories:
            Self.message("marketplace/repositories/list")
        case let .detect(address):
            Self.message("marketplace/repositories/detect", ["repository": .string(address)])
        case let .add(address, type):
            Self.message("marketplace/repositories/add", [
                "repository": .string(address), "category": .string(type.rawValue),
            ])
        case let .remove(id):
            Self.message("marketplace/repositories/remove", ["repository": .string(id)])
        case let .dismissNew(types):
            Self.message("marketplace/repositories/clear_new", [
                "categories": .array(types.map { .string($0.rawValue) }),
            ])
        case let .dismissNewRepository(id):
            Self.message("marketplace/repositories/clear_new", ["repository": .string(id)])
        case let .repository(id):
            Self.message("marketplace/repository/info", ["repository_id": .string(id)])
        case let .releases(id):
            Self.message("marketplace/repository/releases", ["repository_id": .string(id)])
        case let .install(id, version, confirmsReplacingBuiltIn):
            Self.installMessage(id: id, version: version, confirmsReplacingBuiltIn: confirmsReplacingBuiltIn)
        case let .uninstall(id):
            Self.message("marketplace/repository/uninstall", ["repository": .string(id)])
        case let .setPreReleases(id, isIncluded):
            Self.message("marketplace/repository/beta", ["repository": .string(id), "show_beta": .bool(isIncluded)])
        case let .refresh(id):
            Self.message("marketplace/repository/refresh", ["repository": .string(id)])
        }
    }

    private static func message(_ type: String, _ fields: [String: HADashboardValue] = [:]) -> HADashboardValue {
        .object(fields.merging(["type": .string(type)]) { _, type in type })
    }

    private static func installMessage(
        id: String,
        version: String?,
        confirmsReplacingBuiltIn: Bool
    ) -> HADashboardValue {
        var fields: [String: HADashboardValue] = ["repository": .string(id)]
        fields["version"] = version.map(HADashboardValue.string)
        if confirmsReplacingBuiltIn {
            fields["confirm_replace_built_in"] = .bool(true)
        }
        return message("marketplace/repository/install", fields)
    }

    /// Whether the request changes something on the server, so is not sent again on its own.
    public var changesServer: Bool {
        switch self {
        case .info, .repositories, .detect, .repository, .releases:
            false
        case .acceptWarning, .connectGitHub, .add, .remove, .dismissNew, .dismissNewRepository, .install,
             .uninstall, .setPreReleases, .refresh:
            true
        }
    }

    /// Whether the request deletes files or a repository from the list: the pages ask before sending
    /// it. Installing deletes nothing, and is warned about where it is asked for.
    public var isDestructive: Bool {
        switch self {
        case .uninstall, .remove:
            true
        case .info, .acceptWarning, .connectGitHub, .repositories, .detect, .add, .dismissNew,
             .dismissNewRepository, .repository, .releases, .install, .setPreReleases, .refresh:
            false
        }
    }

    /// The flow an answer to ``connectGitHub`` names.
    public static func flowId(from value: HADashboardValue) -> String? {
        MarketplaceRepository.text(value["flow_id"])
    }

    /// The types an answer to ``detect(address:)`` names.
    public static func detectedTypes(from value: HADashboardValue) -> [MarketplaceRepositoryType] {
        MarketplaceRepositoryType.list(from: value["categories"])
    }
}
