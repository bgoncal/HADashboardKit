@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceVocabularyTests {
    @Test func readsTheTypes() {
        #expect(["integration", "plugin", "template", "theme"].map { MarketplaceRepositoryType($0) }
            == [.integration, .plugin, .template, .theme])
        #expect(MarketplaceRepositoryType("appdaemon") == .unknown)
        #expect(MarketplaceRepositoryType(nil) == .unknown)
        #expect(MarketplaceRepositoryType.list(from: ["theme", "netdaemon", "plugin"]) == [.theme, .plugin])
        #expect(MarketplaceRepositoryType.list(from: nil) == [])
    }

    @Test func readsTheStatuses() {
        #expect(["pending-restart", "pending-upgrade", "installed", "new", "default"]
            .map { MarketplaceRepositoryStatus($0) }
            == [.pendingRestart, .pendingUpgrade, .installed, .new, .available])
        #expect(MarketplaceRepositoryStatus("archived") == .unknown)
        #expect(MarketplaceRepositoryStatus.allCases.sorted { $0.order < $1.order }.last == .unknown)
        #expect(MarketplaceRepositoryStatus.allCases.filter(\.isInstalled)
            == [.pendingRestart, .pendingUpgrade, .installed])
    }

    @Test func readsTheErrorCodes() {
        #expect(["github_not_connected", "not_loaded", "github_rate_limited", "warning_not_accepted"]
            .map { MarketplaceErrorCode($0) }
            == [.gitHubNotConnected, .notLoaded, .gitHubRateLimited, .warningNotAccepted])
        #expect(MarketplaceErrorCode("unknown_command") == .unknown)
        #expect(MarketplaceErrorCode(nil) == .unknown)
    }

    @Test func readsTheOtherVocabularies() {
        #expect(["version", "commit", "branch"].map { MarketplaceVersionKind($0) } == [.version, .commit, .unknown])
        #expect(["invalid_token", "rate_limit", "removed", "restore"].map { MarketplaceDisabledReason($0) }
            == [.invalidToken, .rateLimit, .removed, .unknown])
        #expect(["startup", "waiting", "running", "setup", "done"].map { MarketplaceStage($0) }
            == [.startup, .waiting, .running, .setup, .unknown])
        #expect(["storage", "yaml", "auto"].map { MarketplaceResourceMode($0) } == [.storage, .yaml, .unknown])
        #expect(MarketplaceResourceMode.allCases.filter(\.needsManualResource) == [.yaml, .unknown])
        #expect([
            "marketplace_config", "marketplace_reload", "marketplace_repository",
            "marketplace_repository_install_progress", "marketplace_stage", "marketplace_status", "marketplace_more",
        ].map { MarketplaceSignal($0) }
            == [.config, .reload, .repository, .installProgress, .stage, .status, .unknown])
    }

    @Test func tellsTheCommunityOrganizationsFromPeople() {
        #expect(MarketplaceCommunityOrganization(account: "Custom-Cards") == .customCards)
        #expect(MarketplaceCommunityOrganization(account: "custom-components") == .customComponents)
        #expect(MarketplaceCommunityOrganization(account: "home-assistant-community-themes") == .communityThemes)
        #expect(MarketplaceCommunityOrganization(account: "owner") == .unknown)
    }

    @Test func aTabHasItsStatuses() {
        #expect(MarketplaceTab.installed.statuses == [.pendingRestart, .pendingUpgrade, .installed])
        #expect(MarketplaceTab.browse.statuses
            == [.pendingRestart, .pendingUpgrade, .installed, .new, .available])
    }
}
