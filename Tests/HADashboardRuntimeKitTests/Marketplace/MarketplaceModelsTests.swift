import Foundation
@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceModelsTests {
    @Test func readsTheInfo() {
        let info = MarketplaceInfo(value: [
            "categories": ["integration", "plugin", "python_script"],
            "country": "ALL",
            "disabled_reason": "rate_limit",
            "github_connected": true,
            "has_pending_tasks": true,
            "lovelace_mode": "yaml",
            "stage": "running",
            "startup": false,
            "version": "3.0.0",
            "warning_accepted": true,
        ])
        #expect(info == MarketplaceInfo(
            categories: [.integration, .plugin],
            disabledReason: .rateLimit,
            isGitHubConnected: true,
            hasPendingTasks: true,
            resourceMode: .yaml,
            stage: .running,
            version: "3.0.0",
            isWarningAccepted: true
        ))
    }

    @Test func asksForTheWarningUnlessTheServerSaysItWasAccepted() {
        #expect(!MarketplaceInfo(value: .object([:])).isWarningAccepted)
        #expect(MarketplaceInfo(value: ["disabled_reason": ""]).disabledReason == nil)
        #expect(MarketplaceInfo(value: ["disabled_reason": "other"]).disabledReason == .unknown)
    }

    private static let repository: HADashboardValue = [
        "id": "172733314",
        "name": "Solar Helper",
        "full_name": "sample/solar-helper",
        "category": "integration",
        "status": "pending-upgrade",
        "description": "Forecasts",
        "authors": ["@sample", "other"],
        "domain": "solar_helper",
        "available_version": "2.0.0",
        "installed_version": "1.0.0",
        "installed": true,
        "new": false,
        "pending_upgrade": true,
        "can_install": false,
        "custom": false,
        "config_flow": true,
        "homeassistant": "2027.1.0",
        "integration_categories": ["energy", "energy.solar"],
        "connectivity": ["cloud"],
        "topics": ["solar"],
        "downloads": 1200,
        "stars": 340,
        "last_updated": "2026-09-01T00:00:00+00:00",
        "file_name": "",
        "local_path": "/config/custom_components/solar_helper",
        "additional_info": "# Solar",
        "beta": true,
        "default_branch": "dev",
        "issues": 3,
        "replaces_built_in": true,
        "update_entity_id": "update.solar_helper",
        "version_or_commit": "version",
    ]

    @Test func readsARepository() throws {
        let details = try #require(MarketplaceRepositoryDetails(value: Self.repository))
        #expect(details == MarketplaceRepositoryDetails(
            repository: MarketplaceRepository(
                id: "172733314",
                name: "Solar Helper",
                fullName: "sample/solar-helper",
                type: .integration,
                status: .pendingUpgrade,
                summary: "Forecasts",
                authors: ["@sample", "other"],
                domain: "solar_helper",
                availableVersion: "2.0.0",
                installedVersion: "1.0.0",
                isInstalled: true,
                hasUpdate: true,
                canInstall: false,
                hasConfigFlow: true,
                requiredVersion: "2027.1.0",
                integrationCategories: ["energy", "energy.solar"],
                connectivity: ["cloud"],
                topics: ["solar"],
                downloads: 1200,
                stars: 340,
                lastUpdated: Date(timeIntervalSince1970: 1_788_220_800),
                localPath: "/config/custom_components/solar_helper"
            ),
            readme: "# Solar",
            includesPreReleases: true,
            defaultBranch: "dev",
            openIssues: 3,
            replacesBuiltIn: true,
            updateEntityId: "update.solar_helper"
        ))
    }

    @Test func aRepositoryNeedsAnIdAndNothingElse() throws {
        #expect(MarketplaceRepository(value: ["name": "No id"]) == nil)
        let repository = try #require(MarketplaceRepository(value: [
            "id": "1", "full_name": "owner/name", "category": "new_type", "status": "new_status",
            "last_updated": 0,
        ]))
        #expect(repository.name == "owner/name")
        #expect(repository.type == .unknown)
        #expect(repository.status == .unknown)
        #expect(repository.lastUpdated == nil)
        #expect(repository.canInstall)
        #expect(MarketplaceRepository.list(from: [["id": "1"], ["id": ""], "text"]).map(\.id) == ["1"])
    }

    @Test func readsADateInMilliseconds() {
        #expect(MarketplaceRepository(value: ["id": "1", "last_updated": 1_788_220_800_000])?.lastUpdated
            == Date(timeIntervalSince1970: 1_788_220_800))
    }

    @Test func findsARepositoryByItsNameOnGitHub() {
        let repositories = MarketplaceRepository.list(from: [Self.repository])
        #expect(MarketplaceRepository.named("Sample/Solar-Helper", in: repositories)?.id == "172733314")
        #expect(MarketplaceRepository.named("sample/other", in: repositories) == nil)
    }

    private func authors(_ authors: [String]) -> MarketplaceRepository {
        MarketplaceRepository(id: "1", name: "Card", fullName: "owner/repo", type: .plugin, authors: authors)
    }

    @Test func namesItsAuthors() {
        #expect(authors(["@one", "two"]).authorNames == ["one", "two"])
        #expect(authors([]).authorNames == ["owner"])
        #expect(authors(["custom-cards", "@one"]).personalAuthorNames == ["one"])
        #expect(authors(["custom-cards"]).personalAuthorNames == [])
    }

    @Test func hasTheBrandOfAnIntegrationAndTheIconOfItsType() {
        let integration = MarketplaceRepository(
            id: "1", name: "Solar", fullName: "owner/solar", type: .integration, domain: "solar"
        )
        #expect(MarketplaceRepositoryIcon(integration) == .brand(domain: "solar"))
        #expect(MarketplaceRepositoryIcon(integration).serverPath(isDark: false)
            == "/api/brands/marketplace/solar/icon.png")
        #expect(MarketplaceRepositoryIcon(integration).serverPath(isDark: true)
            == "/api/brands/marketplace/solar/dark_icon.png")

        var card = integration
        card.type = .plugin
        #expect(MarketplaceRepositoryIcon(card) == .icon(name: "mdi:view-dashboard"))
        #expect(MarketplaceRepositoryIcon(card).serverPath(isDark: false) == nil)
    }

    @Test func readsTheReleases() {
        let releases = MarketplaceRelease.list(from: [
            ["tag": "2.0.0", "name": "Solar 2", "published_at": "2026-09-01T00:00:00Z", "prerelease": true],
            ["tag": "1.0.0", "name": "1.0.0"],
            ["name": "No tag"],
        ])
        #expect(releases == [
            MarketplaceRelease(
                tag: "2.0.0",
                name: "Solar 2",
                publishedAt: Date(timeIntervalSince1970: 1_788_220_800),
                isPreRelease: true
            ),
            MarketplaceRelease(tag: "1.0.0", name: "1.0.0"),
        ])
        #expect(releases.map(\.title) == ["Solar 2", nil])
    }

    @Test func readsTheProgress() {
        #expect(MarketplaceInstallProgress(value: ["repository": "a/b", "progress": 40])
            == MarketplaceInstallProgress(fullName: "a/b", percentage: 40))
        #expect(MarketplaceInstallProgress(value: ["repository": "a/b", "progress": false])
            == MarketplaceInstallProgress(fullName: "a/b", percentage: nil))
        #expect(MarketplaceInstallProgress(value: ["progress": 40]) == nil)
    }

    @Test func readsAnError() {
        let error = MarketplaceServerError(value: [
            "code": "github_rate_limited",
            "message": "Slow down",
            "translation_domain": "marketplace",
            "translation_key": "rate_limited",
            "translation_placeholders": ["minutes": 5],
        ])
        #expect(error == MarketplaceServerError(
            code: .gitHubRateLimited,
            message: "Slow down",
            translationKey: "component.marketplace.exceptions.rate_limited.message",
            translationPlaceholders: ["minutes": "5"]
        ))
        #expect(error.text { _, placeholders in "Wait \(placeholders["minutes"] ?? "")" } == "Wait 5")
        #expect(error.text { _, _ in nil } == "Slow down")
        #expect(MarketplaceServerError(message: "").text { _, _ in nil } == nil)
    }
}
