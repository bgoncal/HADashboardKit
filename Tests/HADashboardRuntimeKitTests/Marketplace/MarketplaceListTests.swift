import Foundation
@testable import HADashboardRuntimeKit
import Testing

struct MarketplaceListTests {
    private func repository(
        _ id: String,
        type: MarketplaceRepositoryType = .plugin,
        status: MarketplaceRepositoryStatus = .available,
        stars: Int = 0,
        isCustom: Bool = false,
        categories: [String] = [],
        connectivity: [String] = [],
        update: Date? = nil
    ) -> MarketplaceRepository {
        MarketplaceRepository(
            id: id,
            name: "Name \(id)",
            fullName: "owner/\(id)",
            type: type,
            status: status,
            isInstalled: status.isInstalled,
            isNew: status == .new,
            hasUpdate: status == .pendingUpgrade,
            isCustom: isCustom,
            integrationCategories: categories,
            connectivity: connectivity,
            stars: stars,
            lastUpdated: update
        )
    }

    private let words = MarketplaceListWords(
        type: { $0.rawValue },
        integrationCategory: { ["energy": "Energy", "energy.solar": "Solar", "climate": "Climate"][$0] },
        connectivity: { ["zigbee": "Zigbee", "cloud": "Cloud", "odd": ""][$0] }
    )

    private func ids(
        _ arrangement: MarketplaceListArrangement,
        _ repositories: [MarketplaceRepository]
    ) -> [[String]] {
        arrangement.sections(of: repositories, words: words).map { $0.repositories.map(\.id) }
    }

    @Test func groupsByStatusInItsOrder() {
        let repositories = [
            repository("a"), repository("b", status: .new), repository("c", status: .installed),
            repository("d", status: .pendingUpgrade), repository("e", status: .pendingRestart),
            repository("f", status: .unknown),
        ]
        #expect(MarketplaceListArrangement().sections(of: repositories, words: words).map(\.kind) == [
            .status(.pendingRestart), .status(.pendingUpgrade), .status(.installed), .status(.new),
            .status(.available), .status(.unknown),
        ])
    }

    @Test func groupsByTypeNameAndSource() {
        let repositories = [repository("a", type: .theme), repository("b", isCustom: true), repository("c")]
        #expect(MarketplaceListArrangement(grouping: .type).sections(of: repositories, words: words).map(\.kind)
            == [.type(.plugin), .type(.theme)])
        #expect(MarketplaceListArrangement(grouping: .source).sections(of: repositories, words: words).map(\.kind)
            == [.source(.catalog), .source(.custom)])
        #expect(MarketplaceListArrangement(grouping: nil).sections(of: repositories, words: words).map(\.kind)
            == [.all])
        #expect(MarketplaceListArrangement(search: "nothing").sections(of: repositories, words: words) == [])
    }

    @Test func listsInstalledThenNewThenTheMostStarred() {
        let repositories = [
            repository("a", stars: 5), repository("b", stars: 9), repository("c", status: .new),
            repository("d", status: .installed), repository("e", stars: 5),
        ]
        #expect(ids(MarketplaceListArrangement(grouping: nil), repositories) == [["d", "c", "b", "a", "e"]])
    }

    @Test func sortsByAColumnBothWays() {
        let repositories = [repository("a", stars: 5), repository("b", stars: 9), repository("c", stars: 5)]
        #expect(ids(MarketplaceListArrangement(sort: MarketplaceSort(.stars), grouping: nil), repositories)
            == [["a", "c", "b"]])
        #expect(ids(
            MarketplaceListArrangement(sort: MarketplaceSort(.name, isDescending: true), grouping: nil),
            repositories
        ) == [["c", "b", "a"]])
    }

    @Test(arguments: MarketplaceSortColumn.allCases)
    func everyColumnSorts(_ column: MarketplaceSortColumn) {
        let repositories = [repository("a"), repository("b")]
        #expect(ids(MarketplaceListArrangement(sort: MarketplaceSort(column), grouping: nil), repositories)
            == [["a", "b"]])
    }

    @Test func filters() {
        let restart = repository("a", type: .integration, status: .pendingRestart, categories: ["energy.solar"])
        let custom = repository("b", isCustom: true)
        #expect(MarketplaceFilters(statuses: [.installed]).matches(restart))
        #expect(!MarketplaceFilters(statuses: [.installed]).matches(custom))
        #expect(MarketplaceFilters(integrationCategories: ["energy"]).matches(restart))
        #expect(!MarketplaceFilters(integrationCategories: ["ener"]).matches(restart))
        #expect(MarketplaceFilters(types: [.plugin], sources: [.custom]).matches(custom))
        #expect(!MarketplaceFilters(types: [.theme], sources: [.custom]).matches(custom))
        #expect(MarketplaceFilters().isEmpty)
        #expect(MarketplaceFilters(types: [.plugin, .theme], sources: [.custom]).count == 2)
    }

    @Test func aTabDropsFiltersItHasNothingOf() {
        let filters = MarketplaceFilters(statuses: [.new, .installed], integrationCategories: ["energy", "climate"], connectivity: ["cloud", "zigbee"])
        #expect(filters.ofTab(.installed, integrationCategories: ["climate"], connectivity: ["zigbee"])
            == MarketplaceFilters(statuses: [.installed], integrationCategories: ["climate"], connectivity: ["zigbee"]))
        #expect(filters.ofTab(.browse, integrationCategories: nil, connectivity: nil) == filters)
    }

    @Test func aLinkReplacesTheSearchAndKeepsTheSort() {
        var arrangement = MarketplaceListArrangement(
            search: "old", filters: MarketplaceFilters(types: [.theme]), sort: MarketplaceSort(.name)
        )
        arrangement.apply(MarketplaceBrowseLink(filters: MarketplaceFilters(statuses: [.new]), grouping: .type))
        #expect(arrangement == MarketplaceListArrangement(
            filters: MarketplaceFilters(statuses: [.new]), sort: MarketplaceSort(.name), grouping: .type
        ))
    }

    @Test(arguments: [
        ("", true), ("solar", true), ("  SOLAR  ", true), ("fernandez", true), ("solar forecast", true),
        ("solar wind", false), ("sun_helper", true), ("sample/helper", true), ("photovoltaic", true), ("theme", false),
    ])
    func searches(_ text: String, _ isFound: Bool) {
        let repository = MarketplaceRepository(
            id: "1", name: "Solar Helper", fullName: "sample/helper", type: .integration,
            summary: "Shows the forecast", authors: ["@Fernández"], domain: "sun_helper", topics: ["photovoltaic"]
        )
        #expect(MarketplaceSearch(text).results(in: [repository]) == (isFound ? [repository] : []))
    }

    @Test func listsTheCategoriesByNameWithTheirSubcategories() {
        let options = MarketplaceCategoryOption.options(
            in: [repository("a", categories: ["energy.solar", "new_one"]), repository("b", categories: ["climate"])],
            words: words
        )
        #expect(options == [
            MarketplaceCategoryOption(slug: "climate", name: "Climate"),
            MarketplaceCategoryOption(slug: "energy", name: "Energy"),
            MarketplaceCategoryOption(slug: "energy.solar", name: "Solar"),
        ])
        #expect(options.map(\.isSubcategory) == [false, false, true])
    }

    @Test func startsWithSixOfThemByStarsOrByChange() {
        let repositories = (0 ..< 8).map { index in
            repository("\(index)", stars: index * 10, update: Date(timeIntervalSince1970: Double(100 - index)))
        }
        #expect(MarketplaceDiscoverSection.popular.repositories(of: repositories).map(\.id)
            == ["7", "6", "5", "4", "3", "2"])
        #expect(MarketplaceDiscoverSection.updated.repositories(of: repositories).map(\.id)
            == ["0", "1", "2", "3", "4", "5"])
        #expect(MarketplaceDiscoverSection.updated.browseLink.query == "sort=last_updated&direction=desc")
    }

    @Test func findsTheSkippedUpdates() {
        let attributes: [String: [String: HADashboardValue]] = [
            "update.a": ["latest_version": "2.0.0", "skipped_version": "2.0.0"],
            "update.b": ["latest_version": "2.0.0", "skipped_version": "1.0.0"],
            "update.c": ["latest_version": "2.0.0", "skipped_version": "2.0.0"],
        ]
        let ids = MarketplaceSkippedUpdates.repositoryIds(
            entityDevices: ["update.a": "da", "update.b": "db", "update.c": "dc"],
            platforms: ["update.a": "marketplace", "update.b": "marketplace", "update.c": "other"],
            devices: [
                ["id": "da", "identifiers": [["other", "9"], ["marketplace", "1"]]],
                ["id": "db", "identifiers": [["marketplace", "2"]]],
                ["id": "dc", "identifiers": [["marketplace", "3"]]],
            ],
            attributes: { attributes[$0] }
        )
        #expect(ids == ["1"])
    }

    @Test func aSkippedUpdateLeavesItInstalled() {
        var restart = repository("r", status: .pendingRestart)
        restart.hasUpdate = true
        let repositories = [repository("a", status: .pendingUpgrade), restart, repository("b", status: .pendingUpgrade)]
            .applyingSkippedUpdates(["a", "r"])
        #expect(repositories.map(\.status) == [.installed, .pendingRestart, .pendingUpgrade])
        #expect(repositories.map(\.hasUpdate) == [false, false, true])
        #expect(repositories.map(\.isUpdateSkipped) == [true, true, false])
    }

    @Test func aColumnIsSortedUpThenDownThenNotAnyMore() {
        var arrangement = MarketplaceListArrangement(sort: nil)
        arrangement.choose(.stars)
        #expect(arrangement.sort == MarketplaceSort(.stars))
        arrangement.choose(.stars)
        #expect(arrangement.sort == MarketplaceSort(.stars, isDescending: true))
        arrangement.choose(.name)
        #expect(arrangement.sort == MarketplaceSort(.name))
        arrangement.choose(.name)
        arrangement.choose(.name)
        #expect(arrangement.sort == nil)
    }

    @Test func theInstalledTabListsWhatIsInstalled() {
        let repositories = [repository("a"), repository("b", status: .installed)]
        #expect(MarketplaceTab.installed.repositories(of: repositories).map(\.id) == ["b"])
        #expect(MarketplaceTab.browse.repositories(of: repositories).map(\.id) == ["a", "b"])
    }

    @Test func listsCustomRepositoriesByNameAndFindsThemByType() {
        let repositories = [
            repository("b", isCustom: true), repository("a", type: .theme, isCustom: true), repository("c"),
            repository("d", type: .template, isCustom: true),
        ]
        let types: [MarketplaceRepositoryType] = [.plugin, .theme]
        #expect(MarketplaceCustomRepositories.list(in: repositories, types: types).map(\.id) == ["a", "b"])
        #expect(MarketplaceCustomRepositories.list(
            in: repositories, types: types, search: "THEME", typeName: { $0.rawValue }
        ).map(\.id) == ["a"])
        #expect(MarketplaceCustomRepositories.list(in: repositories, types: types, search: "owner/b")
            .map(\.id) == ["b"])
    }

    @Test func anAccountHasAPageAtGitHub() {
        #expect(MarketplaceRepository.gitHubAddress(ofAccount: "nora-lindqvist")?.absoluteString
            == "https://github.com/nora-lindqvist")
        #expect(MarketplaceRepository.gitHubAddress(ofAccount: "Nora L/é")?.absoluteString
            == "https://github.com/Nora%20L%2F%C3%A9")
    }

    @Test func connectivityShowsWhatConnectsInOneOfTheWaysPicked() {
        let both = repository("a", type: .integration, connectivity: ["zigbee", "cloud"])
        let none = repository("b", type: .integration)
        let filters = MarketplaceFilters(connectivity: ["bluetooth", "cloud"])
        #expect(filters.matches(both))
        #expect(!filters.matches(none))
        #expect(!MarketplaceFilters(connectivity: ["bluetooth"]).matches(both))
        #expect(MarketplaceFilters().matches(none))
        #expect(filters.count == 1)
        #expect(!filters.isEmpty)
    }

    @Test func connectivityIsListedByNameWithoutWhatHasNone() {
        let repositories = [
            repository("a", connectivity: ["zigbee", "odd"]), repository("b", connectivity: ["cloud", "zigbee", "new"]),
        ]
        let options = MarketplaceConnectivityOption.options(in: repositories, words: words)
        #expect(options == [.init(slug: "cloud", name: "Cloud"), .init(slug: "zigbee", name: "Zigbee")])
        #expect(options.map(\.id) == ["cloud", "zigbee"])
    }
}
