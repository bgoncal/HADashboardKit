@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceRouteTests {
    @Test(arguments: [
        ("/marketplace", MarketplaceRoute.browse(nil)),
        ("/marketplace/", .browse(nil)),
        ("/marketplace/other", .browse(nil)),
        ("/marketplace/browse", .browse(nil)),
        ("/marketplace/browse?unrelated=1", .browse(nil)),
        ("/marketplace/browse?search=solar", .browse(MarketplaceBrowseLink(search: "solar"))),
        ("/marketplace/discover", .discover),
        ("/marketplace/installed", .installed(nil)),
        ("/marketplace/repository", .missingRepository),
        ("/marketplace/repository/42", .repository(id: "42")),
        ("/marketplace/repositories", .customRepositories),
        (
            "/marketplace/repository?owner=a&repository=b&category=theme",
            .linkedRepository(fullName: "a/b", type: .theme)
        ),
        ("/marketplace/repository?owner=a&repository=b", .linkedRepository(fullName: "a/b", type: nil)),
        (
            "/marketplace/repository?owner=a&repository=b&category=other",
            .linkedRepository(fullName: "a/b", type: nil)
        ),
        ("/marketplace/repository?owner=a", .missingRepository),
        (
            "/marketplace/_my_redirect/hacs_repository?owner=a&repository=b&category=plugin",
            .linkedRepository(fullName: "a/b", type: .plugin)
        ),
        (
            "/marketplace/_my_redirect/marketplace_repository?owner=a&repository=b",
            .linkedRepository(fullName: "a/b", type: nil)
        ),
        ("/marketplace/_my_redirect/marketplace_repository?owner=a", .incompleteRedirect),
        ("/marketplace/_my_redirect/other?owner=a&repository=b", .unsupportedRedirect),
        ("/marketplace/_my_redirect", .unsupportedRedirect),
    ])
    func readsAnAddress(_ address: String, _ route: MarketplaceRoute) {
        #expect(MarketplaceRoute(address: address) == route)
    }

    @Test(arguments: ["/config/marketplace", "/marketplaces", "", "/"])
    func leavesOtherAddressesAlone(_ address: String) {
        #expect(MarketplaceRoute(address: address) == nil)
    }

    @Test(arguments: [
        MarketplaceRoute.discover, .browse(nil), .installed(nil), .repository(id: "42"),
        .linkedRepository(fullName: "a/b", type: .theme), .linkedRepository(fullName: "a/b", type: nil),
        .missingRepository, .customRepositories, .unsupportedRedirect, .incompleteRedirect,
        .browse(MarketplaceBrowseLink(
            search: "solar panel",
            filters: MarketplaceFilters(
                statuses: [.new, .available],
                types: [.plugin],
                sources: [.custom],
                integrationCategories: ["energy", "energy.solar"],
                connectivity: ["zigbee", "cloud"]
            ),
            sort: MarketplaceSort(.lastUpdated, isDescending: true),
            grouping: .type
        )),
    ])
    func writesAnAddressItReads(_ route: MarketplaceRoute) {
        #expect(MarketplaceRoute(address: route.address) == route)
    }

    @Test func knowsItsTab() {
        #expect(MarketplaceRoute.browse(nil).tab == .browse)
        #expect(MarketplaceRoute.installed(nil).tab == .installed)
        #expect(MarketplaceRoute.discover.tab == .discover)
        #expect(MarketplaceRoute.customRepositories.tab == nil)
    }

    @Test func aLinkLeavesOutWhatItDoesNotKnow() {
        #expect(MarketplaceBrowseLink(query: "status=new,other&type=card&source=custom&sort=size&direction=desc")
            == MarketplaceBrowseLink(filters: MarketplaceFilters(statuses: [.new], sources: [.custom])))
        #expect(MarketplaceBrowseLink(query: "sort=stars&direction=desc&group=source") == MarketplaceBrowseLink(
            sort: MarketplaceSort(.stars, isDescending: true),
            grouping: .source
        ))
        #expect(MarketplaceBrowseLink(query: "") == nil)
    }
}
