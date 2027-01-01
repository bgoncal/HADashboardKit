import Foundation

/// What the install dialog is about to do, and what still has to be accepted first
/// (`dialog-marketplace-install.ts`).
public struct MarketplaceInstallPlan: Equatable, Sendable {
    public let details: MarketplaceRepositoryDetails
    /// Whether the versions are listed to choose from.
    public let isChoosingVersion: Bool
    /// The version that was picked, `nil` for a repository that is installed by a commit.
    public private(set) var selectedVersion: String?
    /// Whether someone accepted that it takes the place of a built-in integration.
    public var isReplacementAccepted = false

    public var repository: MarketplaceRepository { details.repository }

    /// - Parameters:
    ///   - reinstalls: Starts with the installed version instead of the newest one.
    ///   - choosesVersion: Lists the versions; they always are when the newest cannot be installed.
    public init(_ details: MarketplaceRepositoryDetails, reinstalls: Bool = false, choosesVersion: Bool = false) {
        self.details = details
        let repository = details.repository
        let selected: String? = if details.versionKind == .commit {
            nil
        } else if reinstalls, !repository.installedVersion.isEmpty {
            repository.installedVersion
        } else {
            repository.availableVersion
        }
        selectedVersion = selected
        isChoosingVersion = selected != nil && (choosesVersion || !repository.canInstall)
    }

    public mutating func select(version: String) {
        guard !version.isEmpty else {
            return
        }
        selectedVersion = version
    }

    /// The version that is installed.
    public var version: String {
        selectedVersion.flatMap { $0.isEmpty ? nil : $0 } ?? repository.availableVersion
    }

    public var action: MarketplaceInstallAction {
        guard repository.isInstalled else {
            return .install
        }
        return version == repository.installedVersion ? .reinstall : .update
    }

    /// Why the version cannot run on this Home Assistant. It can be too old for the newest one and
    /// not for an earlier one.
    public var block: MarketplaceInstallBlock? {
        (selectedVersion ?? repository.availableVersion) == repository.availableVersion
            ? MarketplaceInstallBlock(repository)
            : nil
    }

    /// Whether replacing the built-in integration has to be accepted before anything is installed.
    public var asksForReplacement: Bool {
        details.replacesBuiltIn && !repository.isInstalled
    }

    public var canInstall: Bool {
        block == nil && (!asksForReplacement || isReplacementAccepted)
    }

    /// Whether the new code only runs after a restart. A first installation often can be set up
    /// right away.
    public var needsRestart: Bool {
        repository.type == .integration && repository.isInstalled
    }

    /// The resource to write by hand, where the server does not keep them.
    public func resource(mode: MarketplaceResourceMode) -> MarketplaceResource? {
        repository.type == .plugin && mode.needsManualResource
            ? MarketplaceResource(repository, version: version)
            : nil
    }

    /// The command that installs it.
    public var request: MarketplaceServerRequest {
        .install(id: repository.id, version: version, confirmsReplacingBuiltIn: isReplacementAccepted)
    }
}
