@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceRepositoryLinkTests {
    @Test(arguments: [
        "owner/name", " owner/name\n", "https://github.com/owner/name", "http://www.github.com/owner/name/",
        "github.com/owner/name", "https://github.com/owner/name.git", "git@github.com:owner/name.git",
        "https://github.com/owner/name/tree/main/docs", "https://github.com/owner/name?tab=readme#usage",
        "https://GitHub.com/owner/name",
    ])
    func readsTheRepository(_ text: String) {
        #expect(MarketplaceRepositoryLink(text)?.fullName == "owner/name")
    }

    @Test(arguments: ["owner", "https://github.com/owner", "https://example.com/owner/name", "a b/c", "a/b/c"])
    func tellsWhatNamesNoRepository(_ text: String) throws {
        let link = try #require(MarketplaceRepositoryLink(text))
        #expect(link.fullName == nil)
        #expect(link.address == text)
    }

    @Test func nothingPastedIsNoLink() {
        #expect(MarketplaceRepositoryLink("  \n") == nil)
    }
}
