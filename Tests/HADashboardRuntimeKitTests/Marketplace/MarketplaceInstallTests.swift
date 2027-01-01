@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceInstallTests {
    private func repository(
        type: MarketplaceRepositoryType = .integration,
        status: MarketplaceRepositoryStatus = .available,
        installed: String = "",
        canInstall: Bool = true,
        domain: String? = "solar",
        hasConfigFlow: Bool = true
    ) -> MarketplaceRepository {
        MarketplaceRepository(
            id: "1",
            name: "Solar",
            fullName: "owner/solar",
            type: type,
            status: status,
            domain: domain,
            availableVersion: "2.0.0",
            installedVersion: installed,
            isInstalled: !installed.isEmpty,
            canInstall: canInstall,
            hasConfigFlow: hasConfigFlow,
            fileName: "solar.js"
        )
    }

    private func details(
        _ repository: MarketplaceRepository,
        replacesBuiltIn: Bool = false,
        kind: MarketplaceVersionKind = .version
    ) -> MarketplaceRepositoryDetails {
        MarketplaceRepositoryDetails(repository: repository, replacesBuiltIn: replacesBuiltIn, versionKind: kind)
    }

    @Test func installsTheNewestVersion() {
        let plan = MarketplaceInstallPlan(details(repository()))
        #expect(plan.version == "2.0.0")
        #expect(plan.action == .install)
        #expect(!plan.isChoosingVersion)
        #expect(!plan.needsRestart)
        #expect(plan.canInstall)
        #expect(plan.request == .install(id: "1", version: "2.0.0", confirmsReplacingBuiltIn: false))
    }

    @Test func updatesOrInstallsAgain() {
        #expect(MarketplaceInstallPlan(details(repository(installed: "1.0.0"))).action == .update)
        #expect(MarketplaceInstallPlan(details(repository(installed: "1.0.0"))).needsRestart)

        var plan = MarketplaceInstallPlan(details(repository(installed: "1.0.0")), reinstalls: true)
        #expect(plan.version == "1.0.0")
        #expect(plan.action == .reinstall)
        plan.select(version: "1.5.0")
        plan.select(version: "")
        #expect(plan.version == "1.5.0")
        #expect(plan.action == .update)
    }

    @Test func aCommitHasNoVersionToChoose() {
        let plan = MarketplaceInstallPlan(details(repository(canInstall: false), kind: .commit), choosesVersion: true)
        #expect(plan.selectedVersion == nil)
        #expect(!plan.isChoosingVersion)
        #expect(plan.version == "2.0.0")
        #expect(!plan.canInstall)
    }

    @Test func offersEarlierVersionsWhenTheNewestNeedsMore() {
        var plan = MarketplaceInstallPlan(details(repository(canInstall: false)))
        #expect(plan.isChoosingVersion)
        #expect(plan.block == .requiresNewer)
        #expect(!plan.canInstall)
        plan.select(version: "1.0.0")
        #expect(plan.block == nil)
        #expect(plan.canInstall)
    }

    @Test func asksBeforeReplacingABuiltInIntegration() {
        var plan = MarketplaceInstallPlan(details(repository(), replacesBuiltIn: true))
        #expect(plan.asksForReplacement)
        #expect(!plan.canInstall)
        plan.isReplacementAccepted = true
        #expect(plan.canInstall)
        #expect(plan.request == .install(id: "1", version: "2.0.0", confirmsReplacingBuiltIn: true))

        // It was accepted when it was installed.
        let update = MarketplaceInstallPlan(details(repository(installed: "1.0.0"), replacesBuiltIn: true))
        #expect(!update.asksForReplacement)
        #expect(update.canInstall)
    }

    @Test func saysWhichHomeAssistantItNeeds() {
        var blocked = repository(canInstall: false)
        #expect(MarketplaceInstallBlock(blocked) == .requiresNewer)
        blocked.requiredVersion = "2027.1"
        #expect(MarketplaceInstallBlock(blocked) == .requires(version: "2027.1"))
        blocked.canInstall = true
        #expect(MarketplaceInstallBlock(blocked) == nil)
    }

    @Test(arguments: [
        ("/config/www/community/card", "card.js", "1.0.0", "/local/community/card/card.js?v=1.0.0"),
        ("", "card.js", "1.0.0", "/local/community/renamed-card/card.js?v=1.0.0"),
        (
            "/config/www/community/my card/",
            "card #1.js",
            "v1.0 beta",
            "/local/community/my%20card/card%20%231.js?v=v1.0%20beta"
        ),
    ])
    func namesTheResourceOfACard(_ path: String, _ file: String, _ version: String, _ address: String) {
        let resource = MarketplaceResource(MarketplaceRepository(
            id: "1", name: "Card", fullName: "owner/renamed-card", type: .plugin, fileName: file, localPath: path
        ), version: version)
        #expect(resource.address == address)
        #expect(resource.yaml == "url: \(address)\ntype: module")
    }

    @Test func onlyShowsTheResourceWhereItIsWrittenByHand() {
        let plan = MarketplaceInstallPlan(details(repository(type: .plugin)))
        #expect(plan.resource(mode: .storage) == nil)
        #expect(plan.resource(mode: .yaml)?.address == "/local/community/solar/solar.js?v=2.0.0")
        #expect(MarketplaceInstallPlan(details(repository())).resource(mode: .yaml) == nil)
    }

    @Test func followsUpAnInstallation() {
        func followUp(
            _ before: MarketplaceRepository,
            _ installed: MarketplaceRepository?
        ) -> MarketplaceInstallFollowUp {
            MarketplaceInstallFollowUp(before: before, installed: installed)
        }
        let new = repository()
        #expect(followUp(repository(type: .plugin), nil) == .reload)
        #expect(followUp(repository(type: .theme), nil) == .none)
        #expect(followUp(repository(installed: "1.0.0"), repository(installed: "2.0.0")) == .none)
        #expect(followUp(new, nil) == .none)
        #expect(followUp(new, repository(domain: nil)) == .none)
        #expect(followUp(new, repository(hasConfigFlow: false)) == .readDocumentation)
        #expect(followUp(new, repository(status: .pendingRestart, installed: "2.0.0")) == .none)
        #expect(followUp(new, repository(status: .installed, installed: "2.0.0")) == .setUp(domain: "solar"))
        #expect(MarketplaceInstallFollowUp.needsDetails(of: new))
        #expect(!MarketplaceInstallFollowUp.needsDetails(of: repository(type: .plugin)))
        #expect(!MarketplaceInstallFollowUp.needsDetails(of: repository(installed: "1.0.0")))
    }

    @Test func tellsWhereItStands() {
        var update = repository(status: .pendingUpgrade, installed: "1.0.0")
        update.hasUpdate = true
        var skipped = repository(status: .installed, installed: "1.0.0")
        skipped.isUpdateSkipped = true
        #expect(MarketplaceRepositoryStanding(repository()) == .notInstalled)
        #expect(MarketplaceRepositoryStanding(update) == .updateAvailable)
        #expect(MarketplaceRepositoryStanding(repository(status: .pendingRestart, installed: "1.0.0"))
            == .pendingRestart)
        #expect(MarketplaceRepositoryStanding(skipped) == .updateSkipped)
        #expect(MarketplaceRepositoryStanding(repository(status: .installed, installed: "1.0.0")) == .upToDate)
    }

    @Test func tellsWhatToDoNext() {
        func step(
            _ repository: MarketplaceRepository,
            entries: Int? = nil,
            mode: MarketplaceResourceMode = .storage
        ) -> MarketplaceNextStep? {
            MarketplaceNextStep(repository, entries: entries, resourceMode: mode)
        }
        #expect(step(repository()) == nil)
        #expect(step(repository(), entries: 0) == .setUpIntegration(domain: "solar"))
        #expect(step(repository(), entries: 2) == .openIntegration(domain: "solar"))
        #expect(step(repository(hasConfigFlow: false)) == .readDocumentation)
        #expect(step(repository(type: .plugin)) == .addToDashboard)
        #expect(step(repository(type: .plugin, installed: "1.0.0"), mode: .yaml)
            == .addResource(MarketplaceResource(repository(type: .plugin), version: "1.0.0")))
        #expect(step(repository(type: .theme)) == .selectTheme)
        #expect(step(repository(type: .template)) == .useTemplate)
    }
}
