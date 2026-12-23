import Foundation
@testable import HADashboardRuntimeKit
import HADashboardStrategiesKit
import Testing

/// What a link's page is called against `compute-navigation-path-info.ts`, and the pages offered
/// against `ha-navigation-picker`.
struct NavigationPagesTests {
    private let configuration: HADashboardValue = [
        "views": [
            ["title": "Ground floor", "path": "ground", "icon": "mdi:stairs"], ["path": "_far_away"], [:],
        ],
    ]
    private let pages = NavigationPages(
        panels: [
            "home": ["component_name": "home", "title": "home", "icon": "mdi:home"],
            "my-house": ["component_name": "lovelace", "title": "My house"],
            "map": ["component_name": "map", "title": "map", "icon": "mdi:map"],
            "profile": ["component_name": "profile"],
            "energy": ["component_name": "energy", "title": "energy", "icon": "mdi:lightning-bolt"],
            "untitled": ["component_name": "iframe"],
            "notfound": ["component_name": "notfound"],
            "ssh": [
                "component_name": "app", "title": "Terminal", "icon": "mdi:console", "config": ["addon": "core_ssh"],
            ],
        ],
        areas: [
            DashboardArea(areaId: "attic", name: "Attic", icon: "mdi:home-roof"),
            DashboardArea(areaId: "kitchen", name: "Kitchen"),
        ],
        devices: ["lamp": DashboardDevice(id: "lamp", name: "Lamp", nameByUser: "Reading lamp")]
    )

    @Test(arguments: [
        ("/home", "Overview", "mdi:home"), ("/map?zoom=3", "Map", "mdi:map"), ("map", "Map", "mdi:map"),
        ("/my-house", "My house", "mdi:view-dashboard"), ("/profile", "Profile", "mdi:account"),
        ("/profile/security", "Profile", "mdi:account"), ("/untitled", "untitled", "mdi:link"),
        ("/nowhere/at/all", "nowhere", "mdi:link"), ("", "", "mdi:link"),
        ("/home/areas-attic", "Attic", "mdi:home-roof"), ("/home/areas-kitchen", "Kitchen", "mdi:texture-box"),
        ("/home/areas-gone", "gone", "mdi:texture-box"), ("/config/areas/area/attic", "Attic", "mdi:home-roof"),
        ("/config/devices/device/lamp", "Reading lamp", "mdi:devices"),
        ("/config/devices/device/gone", "gone", "mdi:devices"), ("/config/automation", "Automations", "mdi:robot"),
        ("/config/automation/edit/1", "Automations", "mdi:robot"), ("/config/areas", "config", "mdi:link"),
        ("/app/core_ssh", "Terminal", "mdi:console"), ("/app/other", "other", "mdi:puzzle"),
    ])
    func aPageIsCalledAsTheFrontendCallsIt(path: String, label: String, icon: String) {
        #expect(pages.info(for: path) == NavigationPageInfo(label: label, icon: icon))
    }

    @Test(arguments: [
        ("/my-house/ground", "Ground floor", "mdi:stairs"), ("/my-house/_far_away", "Far Away", "mdi:view-compact"),
        ("/my-house/2", "2", "mdi:view-compact"), ("/my-house/gone", "My house", "mdi:view-dashboard"),
        ("/my-house", "My house", "mdi:view-dashboard"),
    ])
    func aViewIsNamedByItsDashboard(path: String, label: String, icon: String) {
        #expect(pages.info(for: path, configuration: configuration) == NavigationPageInfo(label: label, icon: icon))
    }

    @Test func onlyAViewOfAUsersDashboardNeedsItsConfiguration() {
        #expect(pages.dashboardPaths == ["my-house"])
        #expect(pages.dashboardPath(namingViewAt: "/my-house/ground") == "my-house")
        for path in ["/my-house", "/my-house/", "/my-house/areas-attic", "/home/other", "/gone/view", ""] {
            #expect(pages.dashboardPath(namingViewAt: path) == nil)
        }
    }

    @Test func thePagesOfferedAreTheFrontendsUnderItsHeadings() {
        let targets = pages.targets(
            configurations: ["my-house": configuration],
            appPanels: ["core_ssh": ["title": "Terminal", "icon": "mdi:console"], "plain": [:]]
        )
        #expect(targets.filter { $0.group == .dashboards }.map(\.path) == ["/energy", "/my-house", "/home"])
        #expect(targets.filter { $0.group == .views } == [
            HomeNavigationTarget(path: "/my-house/2", label: "2", icon: "mdi:view-compact", group: .views),
            HomeNavigationTarget(
                path: "/my-house/_far_away", label: "Far Away", icon: "mdi:view-compact", group: .views
            ),
            HomeNavigationTarget(path: "/my-house/ground", label: "Ground floor", icon: "mdi:stairs", group: .views),
        ])
        #expect(targets.filter { $0.group == .apps } == [
            HomeNavigationTarget(path: "/app/plain", label: "plain", icon: "mdi:puzzle", group: .apps),
            HomeNavigationTarget(path: "/app/core_ssh", label: "Terminal", icon: "mdi:console", group: .apps),
        ])
        #expect(targets.filter { $0.group == .otherRoutes }.map(\.label) == [
            "Automations", "Devices", "Entities", "Integrations", "Map", "Profile", "Scenes", "Scripts", "Tools",
            "untitled",
        ])
        #expect(NavigationPageGroup.allCases.flatMap { group in targets.filter { $0.group == group } } == targets)
        #expect(targets.map(\.id) == targets.map(\.path))
    }

    @Test func aServerThatDidNotAnswerStillOffersTheSettings() {
        #expect(NavigationPages(panels: nil).targets().count == NavigationConfigRoute.allCases.count)
    }

    @Test func theMarketplaceHasANameOfItsOwn() {
        let panels: HADashboardValue = ["marketplace": ["title": "marketplace", "icon": "mdi:storefront"]]
        #expect(NavigationPages(panels: panels).info(for: "/marketplace").label == "Marketplace")
        #expect(NavigationPages(panels: panels).targets().contains { $0.label == "Marketplace" })
    }

    @Test func theServersTitlesAreTranslatedAndTheUsersAreNot() {
        let strings = NavigationPageStrings()
        #expect(strings.panelTitle(for: "states") == "Overview")
        #expect(strings.panelTitle(for: "media_browser") == "Media")
        #expect(strings.panelTitle(for: "todo") == "To-do lists")
        #expect(strings.panelTitle(for: "My house") == nil)
        #expect(Set(strings.routeTitles.keys) == Set(NavigationConfigRoute.allCases))
        #expect(Set(strings.groupTitles.keys) == Set(NavigationPageGroup.allCases))
    }
}
