import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The app store as its page lists it (`ha-config-apps-available.ts`, `supervisor-apps-repository.ts`).
struct AppStoreTests {
    private static let store = AppStore(value: [
        "addons": [
            ["slug": "core_samba", "name": "Samba share", "description": "SMB/CIFS", "repository": "core"],
            ["slug": "core_mosquitto", "name": "mosquitto broker", "description": "MQTT", "repository": "core",
             "installed": true, "update_available": true],
            ["slug": "local_x", "name": "X", "description": "Mine", "repository": "local"],
            ["slug": "a0_grafana", "name": "Gráfana", "description": "Analytics", "repository": "a0",
             "available": false],
            ["slug": "zz_tool", "name": "Tool", "description": "A tool", "repository": "zz"],
        ],
        "repositories": [
            ["slug": "zz", "name": "zeta apps", "source": "https://example.com/zz", "url": "", "maintainer": "Z"],
            ["slug": "a0", "name": "Community", "source": "https://example.com/a0", "url": "https://a0",
             "maintainer": "A"],
            ["slug": "core", "name": "Official apps", "source": "core", "url": "", "maintainer": "HA"],
            ["slug": "local", "name": "Local apps", "source": "local", "url": "", "maintainer": "you"],
            ["slug": "empty", "name": "Aardvark", "source": "https://example.com/e", "url": "", "maintainer": ""],
        ],
    ])

    @Test func theStoreIsRead() {
        #expect(Self.store.apps.count == 5)
        #expect(Self.store.repositories.count == 5)
        #expect(Self.store.repositories[1] == AppRepository(
            slug: "a0", name: "Community", source: "https://example.com/a0", url: "https://a0", maintainer: "A"
        ))
        #expect(Self.store.apps[1].isInstalledInStore)
        #expect(!Self.store.apps[0].isInstalledInStore)
        #expect(Self.store.apps[0].repository == "core")
        #expect(AppStore(value: .null) == AppStore())
    }

    @Test func theRepositoriesAreInTheStoresOrder() {
        // The local one, the core one, then the others by name whatever its case.
        #expect(Self.store.sortedRepositories.map(\.slug) == ["local", "core", "empty", "a0", "zz"])
    }

    @Test func theSectionsAreTheRepositoriesThatHaveAppsEachByName() {
        let sections = Self.store.sections(filter: "", locale: Locale(identifier: "en"))
        #expect(sections.map(\.id) == ["local", "core", "a0", "zz"])
        #expect(sections[1].apps.map(\.slug) == ["core_mosquitto", "core_samba"])
    }

    @Test func aSearchLeavesTheAppsThatHoldTheText() {
        let locale = Locale(identifier: "en")
        let found = Self.store.sections(filter: "mqtt", locale: locale)
        // Every repository with apps stays, to say that nothing was found in it.
        #expect(found.map(\.id) == ["local", "core", "a0", "zz"])
        #expect(found.map(\.apps.count) == [0, 1, 0, 0])
        #expect(found[1].apps.first?.slug == "core_mosquitto")
        // By name, description or slug, whatever the case or the accents.
        #expect(Self.store.sections(filter: "GRAFANA", locale: locale)[2].apps.map(\.slug) == ["a0_grafana"])
        #expect(Self.store.sections(filter: "zz_", locale: locale)[3].apps.map(\.slug) == ["zz_tool"])
        #expect(Self.store.sections(filter: "  ", locale: locale).map(\.apps.count) == [1, 2, 1, 1])
    }
}
