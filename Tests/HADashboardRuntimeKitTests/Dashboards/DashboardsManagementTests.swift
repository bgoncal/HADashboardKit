import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The dashboards' settings: what is listed, what a row offers, and what the dialogs hold and send,
/// as the frontend's `ha-config-lovelace-dashboards` and its dialogs do it.
struct DashboardsManagementTests {
    private let dashboards: HADashboardValue = [
        [
            "id": "every_card", "url_path": "every-card", "title": "Every card", "icon": "mdi:cards-variant",
            "show_in_sidebar": true, "require_admin": false, "mode": "storage",
        ],
        [
            "id": "wall", "url_path": "wall-tablet", "title": "Wall tablet", "mode": "yaml", "filename": "wall.yaml",
            "require_admin": true, "show_in_sidebar": false,
        ],
        ["id": "map", "icon": "mdi:map", "title": "Map", "url_path": "map", "mode": "storage"],
        ["title": "No address"],
    ]
    private let panels: HADashboardValue = [
        "config": ["component_name": "config", "title": "config", "url_path": "config", "require_admin": true],
        "light": [
            "component_name": "light", "icon": "mdi:lamps", "title": "light", "url_path": "light",
            "require_admin": false, "show_in_sidebar": true,
        ],
        "home": ["component_name": "home", "icon": "mdi:home", "title": "home", "url_path": "home"],
        "map": ["component_name": "lovelace", "title": "Map", "url_path": "map"],
    ]

    // MARK: - Vocabularies

    @Test func vocabulariesAreNamedAsTheServerAndTheFrontendNameThem() {
        #expect(DashboardConfigMode.allCases.map(\.rawValue) == ["storage", "yaml", "unknown"])
        #expect(ManagedDashboardKind.allCases.map(\.rawValue) == ["built_in", "user_created"])
        #expect(ManagedDashboardAction.allCases.map(\.rawValue) == [
            "set_as_default", "edit_panel", "edit", "duplicate", "delete",
        ])
        #expect(DashboardResourceType.allCases.map(\.rawValue) == ["module", "css", "js", "html", "unknown"])
        #expect(NewDashboardOption.allCases.map(\.rawValue) == ["empty", "original-states", "map", "iframe"])
        #expect(NewDashboardOption.strategies.map(\.rawValue) == ["original-states", "map", "iframe"])
        #expect(DashboardsSystemDataKey.allCases.map(\.rawValue) == ["core", "energy"])
        #expect(DashboardsUserDataKey.allCases.map(\.rawValue) == ["core", "sidebar", "energy"])
        #expect(StatisticKind.allCases.map(\.rawValue) == ["sum", "mean"])
        #expect(ManagedDashboard.builtInPanels == ["home", "light", "security", "climate", "energy", "maintenance"])
    }

    @Test func anUnmappedValueIsUnknown() {
        #expect(DashboardConfigMode(serverValue: "cloud") == .unknown)
        #expect(DashboardConfigMode(serverValue: nil) == .unknown)
        #expect(DashboardConfigMode(serverValue: "yaml") == .yaml)
        #expect(DashboardResourceType(serverValue: "wasm") == .unknown)
        #expect(DashboardResourceType(serverValue: "module") == .module)
    }

    // MARK: - The list

    @Test func theListIsTheBuiltInDashboardsThenTheUsersByTitle() {
        let items = ManagedDashboard.items(dashboards: dashboards, panels: panels, defaultPanel: "home")
        #expect(items.map(\.urlPath) == ["home", "light", "every-card", "map", "wall-tablet"])
        #expect(items.map(\.kind) == [.builtIn, .builtIn, .userCreated, .userCreated, .userCreated])
        #expect(items.map(\.isDefault) == [true, false, false, false, false])
        #expect(items[0] == ManagedDashboard(
            urlPath: "home",
            title: "home",
            icon: "mdi:home",
            kind: .builtIn,
            showsInSidebar: false,
            isDefault: true
        ))
        #expect(items[4] == ManagedDashboard(
            dashboardId: "wall",
            urlPath: "wall-tablet",
            title: "Wall tablet",
            mode: .yaml,
            filename: "wall.yaml",
            requiresAdmin: true,
            showsInSidebar: false
        ))
        #expect(ManagedDashboard.items(dashboards: nil, panels: nil, defaultPanel: "home").isEmpty)
    }

    @Test func theDefaultDashboardIsTheOneKeptForEveryoneOrTheOverview() {
        #expect(ManagedDashboard.defaultPanel(systemData: nil) == "home")
        #expect(ManagedDashboard.defaultPanel(systemData: .null) == "home")
        #expect(ManagedDashboard.defaultPanel(systemData: ["default_panel": ""]) == "home")
        #expect(ManagedDashboard.defaultPanel(systemData: ["default_panel": "map"]) == "map")
        let items = ManagedDashboard.items(dashboards: dashboards, panels: panels, defaultPanel: "map")
        #expect(items.filter(\.isDefault).map(\.urlPath) == ["map"])
    }

    @Test func aRowOffersWhatItsKindOfDashboardAllows() {
        let items = ManagedDashboard.items(dashboards: dashboards, panels: panels, defaultPanel: "home")
        #expect(items[0].actions == [.setAsDefault, .editPanel])
        #expect(items[2].actions == [.setAsDefault, .edit, .duplicate, .delete])
        // A dashboard written in YAML can only be made the default.
        #expect(items[4].actions == [.setAsDefault])
    }

    @Test func aNewDashboardCannotTakeAnAddressThatIsInUse() {
        let items = ManagedDashboard.items(dashboards: dashboards, panels: panels, defaultPanel: "home")
        #expect(ManagedDashboard.takenURLPaths(dashboards: items, panels: panels) == [
            "home", "light", "every-card", "map", "wall-tablet", "config", "lovelace",
        ])
    }

    // MARK: - Addresses

    @Test func aTitleBecomesAnAddressAsTheFrontendSlugsIt() {
        // From the frontend's own `slugify`, run in Node.
        let vectors: [(String, String, String)] = [
            ("Living Room", "living_room", "living-room"),
            ("Rooms", "rooms", "rooms"),
            ("My  Dashboard!", "my_dashboard", "my-dashboard"),
            ("Küche & Bad", "kuche_bad", "kuche-bad"),
            ("Été à la plage", "ete_a_la_plage", "ete-a-la-plage"),
            ("1,000 lights", "1000_lights", "1000-lights"),
            ("a,b", "a_b", "a-b"),
            ("İstanbul", "i_stanbul", "i-stanbul"),
            ("Москва щи", "moskva_shchi", "moskva-shchi"),
            ("___", "unknown", "unknown"),
            ("", "", ""),
            ("Wall-Tablet 2", "wall_tablet_2", "wall-tablet-2"),
            ("ÀÉÎÕÜ", "aeiou", "aeiou"),
            ("emoji 🎉 party", "emoji_party", "emoji-party"),
            ("ъь", "unknown", "unknown"),
            ("Єдність", "iednist", "iednist"),
            ("x·y", "x_y", "x-y"),
            ("Straße", "strase", "strase"),
            ("ǅemal", "emal", "emal"),
            ("tab\there", "tab_here", "tab-here"),
            ("CamelCase", "camelcase", "camelcase"),
            ("9 to 5", "9_to_5", "9-to-5"),
            ("1,2,3", "123", "123"),
        ]
        for (value, underscored, dashed) in vectors {
            #expect(DashboardSlug.slugify(value) == underscored, "\(value)")
            #expect(DashboardSlug.slugify(value, delimiter: "-") == dashed, "\(value)")
        }
        #expect(DashboardSlug.from.count == DashboardSlug.to.count + 1)
    }

    @Test func aNewDashboardsAddressHoldsADashAndIsFree() {
        #expect(DashboardSlug.urlPath(forTitle: "Living Room", taken: nil) == "living-room")
        #expect(DashboardSlug.urlPath(forTitle: "Rooms", taken: nil) == "dashboard-rooms")
        #expect(DashboardSlug.urlPath(forTitle: "Rooms", taken: ["dashboard-rooms"]) == "dashboard-rooms-2")
        #expect(
            DashboardSlug.urlPath(forTitle: "Rooms", taken: ["dashboard-rooms", "dashboard-rooms-2"])
                == "dashboard-rooms-3"
        )
        #expect(DashboardSlug.urlPath(forTitle: "Rooms", taken: ["other"]) == "dashboard-rooms")
    }

    @Test func anAddressNeedsADashAndPlainCharacters() {
        for valid in ["living-room", "a-b", "Wall_Tablet-2", "a--b", "---", "a-b-c"] {
            #expect(DashboardSlug.isValidURLPath(valid), "\(valid)")
        }
        for invalid in ["", "rooms", "lovelace", "living room", "a-", "-a", "é-a", "a-b!", "a/b-c", "-", "--", "-a-"] {
            #expect(!DashboardSlug.isValidURLPath(invalid), "\(invalid)")
        }
    }

    // MARK: - A dashboard's dialog

    @Test func aNewDashboardsAddressFollowsItsTitleUntilItIsTyped() {
        var draft = DashboardDraft(suggestedTitle: nil, suggestedIcon: nil, taken: ["map"])
        #expect(draft == DashboardDraft())
        #expect(!draft.isTitleValid)
        draft.setTitle("Rooms", taken: ["dashboard-rooms"])
        #expect(draft.urlPath == "dashboard-rooms-2")
        #expect(!draft.isURLPathRefused)
        draft.setURLPath("my rooms")
        #expect(draft.isURLPathRefused)
        draft.setTitle("Other", taken: nil)
        #expect(draft.urlPath == "my rooms")
        draft.setURLPath("my-rooms")
        #expect(!draft.isURLPathRefused)
        #expect(draft.isTitleValid)
        draft.setTitle("   ", taken: nil)
        #expect(!draft.isTitleValid)
    }

    @Test func aKindOfDashboardSuggestsItsTitleIconAndAddress() {
        let suggestion = NewDashboardOption.map.suggestion(mapTitle: "Map")
        let draft = DashboardDraft(suggestedTitle: suggestion.title, suggestedIcon: suggestion.icon, taken: ["map"])
        #expect(draft.title == "Map")
        #expect(draft.icon == "mdi:map")
        #expect(draft.urlPath == "dashboard-map")
        #expect(NewDashboardOption.empty.suggestion(mapTitle: "Map").title == nil)
        #expect(NewDashboardOption.allCases.filter(\.requiresConfiguration) == [.webpage])
    }

    @Test func aDashboardsDialogOpensOnWhatTheDashboardHas() {
        let items = ManagedDashboard.items(dashboards: dashboards, panels: panels, defaultPanel: "home")
        #expect(DashboardDraft(items[2]) == DashboardDraft(
            title: "Every card",
            icon: "mdi:cards-variant",
            urlPath: "every-card",
            requiresAdmin: false,
            showsInSidebar: true
        ))
    }

    @Test func aNewDashboardStartsWithItsKindsConfiguration() {
        #expect(NewDashboardOption.empty.config(sectionTitle: "New section") == [
            "views": [[
                "type": "sections",
                "sections": [["type": "grid", "cards": [["type": "heading", "heading": "New section"]]]],
            ]],
        ])
        #expect(NewDashboardOption.map.config(sectionTitle: "x") == ["strategy": ["type": "map"]])
        #expect(
            NewDashboardOption.overviewLegacy.config(sectionTitle: "x") == ["strategy": ["type": "original-states"]]
        )
        #expect(NewDashboardOption.webpage.config(sectionTitle: "x", options: ["url": "https://example.com"]) == [
            "strategy": ["type": "iframe", "url": "https://example.com"],
        ])
    }

    // MARK: - A built-in panel's dialog

    @Test func onlyWhatChangedOfAPanelIsSent() {
        let original = DashboardDraft(title: "Lights", icon: "mdi:lamps", requiresAdmin: false, showsInSidebar: true)
        #expect(PanelUpdates(from: original, to: original).isEmpty)
        var edited = original
        edited.title = "Lamps"
        edited.showsInSidebar = false
        #expect(PanelUpdates(from: original, to: edited).fields == ["title": "Lamps", "show_in_sidebar": false])
        edited = original
        edited.icon = ""
        edited.requiresAdmin = true
        #expect(PanelUpdates(from: original, to: edited).fields == ["icon": .null, "require_admin": true])
        #expect(PanelUpdates.reset.fields == [
            "title": .null, "icon": .null, "require_admin": .null, "show_in_sidebar": .null,
        ])
    }

    // MARK: - Resources

    @Test func resourcesAreListedByAddress() {
        let resources = DashboardResource.resources([
            ["id": "b", "type": "css", "url": "/local/z.css"],
            ["id": "a", "type": "module", "url": "/hacsfiles/card/card.js"],
            ["type": "wasm", "url": "/local/a.wasm"],
            ["id": "x"],
        ])
        #expect(resources == [
            DashboardResource(id: "a", type: .module, url: "/hacsfiles/card/card.js"),
            DashboardResource(id: "/local/a.wasm", type: .unknown, url: "/local/a.wasm"),
            DashboardResource(id: "b", type: .css, url: "/local/z.css"),
        ])
        #expect(DashboardResource.resources(nil).isEmpty)
    }

    @Test func aResourcesTypeIsSuggestedByItsEnding() {
        #expect(DashboardResourceType.detected(fromURL: "/local/card.js") == .module)
        #expect(DashboardResourceType.detected(fromURL: "/local/style.css") == .css)
        #expect(DashboardResourceType.detected(fromURL: "/local/card.js?v=2") == nil)
        #expect(DashboardResourceType.detected(fromURL: "/local/card") == nil)
        #expect(DashboardResourceType.detected(fromURL: "") == nil)
    }

    @Test func deprecatedTypesAreOnlyOfferedToAResourceThatIsOne() {
        #expect(DashboardResourceType.offered(for: nil) == [.module, .css])
        #expect(DashboardResourceType.offered(for: .module) == [.module, .css])
        #expect(DashboardResourceType.offered(for: .js) == [.module, .css, .js])
        #expect(DashboardResourceType.offered(for: .html) == [.module, .css, .html])
        #expect(DashboardResourceType.offered(for: .unknown) == [.module, .css])
    }

    // MARK: - Duplicating

    @Test func onlyTheFirstPartOfAPathIsPointedAtTheCopy() {
        let expected = [
            "/rooms/kitchen": "/copy/kitchen",
            "/rooms": "/copy",
            "/rooms?edit=1": "/copy?edit=1",
            "/rooms#top": "/copy#top",
            "/rooms-2/a": "/rooms-2/a",
            "/other/rooms": "/other/rooms",
            "rooms/a": "rooms/a",
        ]
        for (path, replaced) in expected {
            #expect(DashboardLinkReplacer.replaceDashboard(inPath: path, from: "rooms", to: "copy") == replaced)
        }
    }

    @Test func aCopysLinksToItselfArePointedAtIt() {
        let config: HADashboardValue = [
            "views": [[
                "path": "rooms",
                "cards": [
                    ["type": "button", "tap_action": ["action": "navigate", "navigation_path": "/rooms/kitchen"]],
                    ["type": "button", "tap_action": ["action": "url", "url_path": "/rooms"]],
                    ["type": "area", "navigation_path": "/rooms/bath"],
                    ["type": "weblink", "url": "/rooms/x"],
                    ["type": "iframe", "url": "/elsewhere"],
                    ["type": "cast", "dashboard": "rooms"],
                    ["type": "cast", "dashboard": "other"],
                    ["type": "markdown", "content": "/rooms/kitchen"],
                    ["strategy": ["type": "x", "navigation_path": "/rooms/kept", "action": "navigate"]],
                ],
            ]],
        ]
        #expect(DashboardLinkReplacer.replaceLinks(in: config, from: "rooms", to: "copy") == [
            "views": [[
                "path": "rooms",
                "cards": [
                    ["type": "button", "tap_action": ["action": "navigate", "navigation_path": "/copy/kitchen"]],
                    ["type": "button", "tap_action": ["action": "url", "url_path": "/copy"]],
                    ["type": "area", "navigation_path": "/copy/bath"],
                    ["type": "weblink", "url": "/copy/x"],
                    ["type": "iframe", "url": "/elsewhere"],
                    ["type": "cast", "dashboard": "copy"],
                    ["type": "cast", "dashboard": "other"],
                    ["type": "markdown", "content": "/rooms/kitchen"],
                    ["strategy": ["type": "x", "navigation_path": "/rooms/kept", "action": "navigate"]],
                ],
            ]],
        ])
        let generated: HADashboardValue = ["strategy": ["type": "map"]]
        #expect(DashboardLinkReplacer.replaceLinks(in: generated, from: "rooms", to: "copy") == generated)
    }

    // MARK: - Taking control

    @Test func takingControlStoresTheGeneratedDashboardOrAnEmptyOne() {
        let generated: HADashboardValue = ["views": [["title": "Living room", "cards": []]]]
        #expect(DashboardTakeControl.config(startsEmpty: false, generated: generated) == generated)
        #expect(DashboardTakeControl.config(startsEmpty: true, generated: generated) == ["views": [["title": "Home"]]])
    }

    @Test func aDashboardWithoutStoredConfigurationIsToldFromAFailure() {
        #expect(DashboardTakeControl.isMissingConfig("Unknown config specified: nope-nope"))
        #expect(DashboardTakeControl.isMissingConfig("config_not_found"))
        #expect(DashboardTakeControl.isMissingConfig("No config found."))
        #expect(!DashboardTakeControl.isMissingConfig("Unauthorized"))
        #expect(!DashboardTakeControl.isMissingConfig(nil))
    }
}
