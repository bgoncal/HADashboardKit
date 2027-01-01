@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceUninstallTests {
    private func repository(
        _ id: String,
        type: MarketplaceRepositoryType = .integration,
        domain: String?,
        isInstalled: Bool = true
    ) -> MarketplaceRepository {
        MarketplaceRepository(
            id: id, name: id, fullName: "owner/\(id)", type: type, domain: domain, isInstalled: isInstalled
        )
    }

    private let entries = ConfigEntry.list(from: [
        ["entry_id": "e1", "domain": "solar", "title": "Roof"],
        ["entry_id": "e2", "domain": "solar", "title": "Garage"],
        ["entry_id": "e3", "domain": "other", "title": "Other"],
    ])

    @Test func groupsWhatSharesAnIntegration() {
        let uninstall = MarketplaceUninstall([
            repository("a", domain: "solar"), repository("b", type: .theme, domain: nil),
            repository("c", domain: "solar"), repository("d", domain: "wind"),
        ], entries: entries)
        #expect(uninstall.units.map(\.id) == ["solar", "b", "wind"])
        #expect(uninstall.units.map { $0.repositories.map(\.id) } == [["a", "c"], ["b"], ["d"]])
        #expect(uninstall.units.map(\.entryIds) == [["e1", "e2"], [], []])
        #expect(uninstall.count == 4)
        #expect(uninstall.inUseCount == 2)
    }

    @Test func offersWhatIsLeftOfAnIntegration() {
        let repositories = [
            repository("a", type: .plugin, domain: "wind"), repository("b", domain: "wind", isInstalled: false),
            repository("c", domain: "wind"), repository("d", domain: "solar"),
        ]
        #expect(MarketplaceUninstall.leftover(of: "wind", in: repositories, entries: entries)?.id == "c")
        // Another entry still uses its files.
        #expect(MarketplaceUninstall.leftover(of: "solar", in: repositories, entries: entries) == nil)
        #expect(MarketplaceUninstall.leftover(of: "hue", in: repositories, entries: entries) == nil)
    }
}
