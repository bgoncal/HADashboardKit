import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The banner about the new overview against `ha-panel-home`'s `_showBanner` and `_learnMore`,
/// and the pages a shortcut can lead to.
struct HomeNewOverviewNoticeTests {
    private let panels: HADashboardValue = [
        "home": ["title": "home", "icon": "mdi:home"],
        "lovelace": ["title": "lovelace", "config": .null],
        "map": ["title": "Map", "icon": "mdi:map"],
        "profile": ["component_name": "profile"],
    ]

    @Test func itShowsForAServerOnboardedBeforeTheNewOverview() {
        #expect(HomeNewOverviewNotice.shows(home: .null, isRunning: true, onboardedVersion: nil, panels: panels))
        #expect(HomeNewOverviewNotice.shows(home: [:], isRunning: true, onboardedVersion: "2026.1.3", panels: panels))
        #expect(HomeNewOverviewNotice.shows(home: [:], isRunning: true, onboardedVersion: "2025.12.0", panels: nil))
    }

    @Test func itDoesNotShowOtherwise() {
        // Not read yet, dismissed, not running, a new server, a server that kept its old overview.
        #expect(!HomeNewOverviewNotice.shows(home: nil, isRunning: true, onboardedVersion: nil, panels: panels))
        #expect(!HomeNewOverviewNotice.shows(
            home: ["welcome_banner_dismissed": true], isRunning: true, onboardedVersion: nil, panels: panels
        ))
        #expect(!HomeNewOverviewNotice.shows(home: [:], isRunning: false, onboardedVersion: nil, panels: panels))
        #expect(!HomeNewOverviewNotice.shows(home: [:], isRunning: true, onboardedVersion: "2026.2.0", panels: panels))
        #expect(!HomeNewOverviewNotice.shows(home: [:], isRunning: true, onboardedVersion: "2027.1", panels: panels))
        #expect(!HomeNewOverviewNotice.shows(
            home: [:], isRunning: true, onboardedVersion: nil, panels: ["lovelace": ["config": ["mode": "storage"]]]
        ))
    }

    @Test func theOldOverviewIsAPanelWithAConfiguration() {
        #expect(!HomeNewOverviewNotice.hasLegacyOverview(nil))
        #expect(!HomeNewOverviewNotice.hasLegacyOverview(panels))
        #expect(!HomeNewOverviewNotice.hasLegacyOverview(["lovelace": ["config": false]]))
        #expect(!HomeNewOverviewNotice.hasLegacyOverview(["lovelace": ["config": ""]]))
        #expect(HomeNewOverviewNotice.hasLegacyOverview(["lovelace": ["config": true]]))
        #expect(HomeNewOverviewNotice.hasLegacyOverview(["lovelace": ["config": "yaml"]]))
        #expect(HomeNewOverviewNotice.hasLegacyOverview(["lovelace": ["config": [:]]]))
    }

    @Test func readingTheNoticeKeepsEverythingElse() {
        #expect(HomeNewOverviewNotice.dismissed(nil) == ["welcome_banner_dismissed": true])
        #expect(HomeNewOverviewNotice.dismissed(["favorite_entities": ["light.a"]]) == [
            "favorite_entities": ["light.a"], "welcome_banner_dismissed": true,
        ])
    }

    @Test func aShortcutCanLeadToThePanelsWithATitleAndToTheAreas() {
        let targets = HomeNavigationTarget.targets(
            panels: panels,
            panelTitles: ["home": "Overview", "lovelace": "Dashboard"],
            areas: [("kitchen", "Kitchen"), ("attic", "Attic")]
        )
        #expect(targets == [
            HomeNavigationTarget(path: "/lovelace", label: "Dashboard"),
            HomeNavigationTarget(path: "/map", label: "Map", icon: "mdi:map"),
            HomeNavigationTarget(path: "/home", label: "Overview", icon: "mdi:home"),
            HomeNavigationTarget(path: "/home/areas-attic", label: "Attic", icon: "mdi:texture-box"),
            HomeNavigationTarget(path: "/home/areas-kitchen", label: "Kitchen", icon: "mdi:texture-box"),
        ])
        #expect(targets.map(\.id) == targets.map(\.path))
        #expect(HomeNavigationTarget.target(for: "/map", in: targets)?.label == "Map")
        #expect(HomeNavigationTarget.target(for: "/nowhere", in: targets) == nil)
    }

    @Test func theWordsAreTheFrontends() {
        let strings = HomeEditingStrings()
        #expect(
            strings.areasHint(strings.areasPage) == "You can rearrange your floors and areas in the order that "
                + "best represents your house on the areas page."
        )
        #expect(strings.newOverviewExistingDashboardsDescription(strings.newOverviewDashboardSettings).hasSuffix(
            "using the \"Overview (legacy)\" template in dashboard settings and set it as default."
        ))
        #expect(HomeShortcutSummaryKey.defaults.map(strings.summaryName) == [
            "Lights", "Climate", "Security", "Media players", "Maintenance", "Weather", "Today's energy",
        ])
        #expect(strings.summaryName(.unknown) == "unknown")
        #expect(strings.colorName(.deepOrange) == "Deep orange")
        strings.colorNames["deep-orange"] = "Oranje"
        #expect(strings.colorName(.deepOrange) == "Oranje")
    }
}
