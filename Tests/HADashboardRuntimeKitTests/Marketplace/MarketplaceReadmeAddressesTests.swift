@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceReadmeAddressesTests {
    private static let raw = "https://raw.githubusercontent.com/owner/repo"
    private static let blob = "https://github.com/owner/repo/blob"

    @Test(arguments: [
        ("\(blob)/main/card.png", "\(raw)/main/card.png"),
        ("\(blob)/main/GUIDE.md", "\(blob)/main/GUIDE.md"),
        ("docs/setup.md", "\(blob)/v1.0.0/docs/setup.md"),
        ("docs/setup.md#usage", "\(blob)/v1.0.0/docs/setup.md#usage"),
        ("images/card.png", "\(raw)/v1.0.0/images/card.png"),
        ("/images/card.png", "\(raw)/v1.0.0/images/card.png"),
        ("./card.png", "\(raw)/v1.0.0/card.png"),
        ("#installation", "#installation"),
        ("https://example.com/page", "https://example.com/page"),
        (" https://example.com/setup", "https://example.com/setup"),
        ("mailto:maintainer@example.com", "mailto:maintainer@example.com"),
        ("//example.com/a.png", "//example.com/a.png"),
    ])
    func pointsIntoTheRepository(_ address: String, _ expected: String) {
        let addresses = MarketplaceReadmeAddresses(fullName: "owner/repo", reference: "v1.0.0")
        #expect(addresses.resolved(address) == expected)
    }

    private func reference(available: String, installed: String) -> String {
        MarketplaceReadmeAddresses(MarketplaceRepositoryDetails(repository: MarketplaceRepository(
            id: "42",
            name: "Card",
            fullName: "owner/repo",
            type: .plugin,
            availableVersion: available,
            installedVersion: installed,
            isInstalled: !installed.isEmpty
        ))).reference
    }

    @Test func usesTheInstalledVersionThenTheNewestThenTheBranch() {
        #expect(reference(available: "v1.0.0", installed: "v0.9.0") == "v0.9.0")
        #expect(reference(available: "v1.0.0", installed: "") == "v1.0.0")
        #expect(reference(available: "", installed: "") == "main")
    }
}
