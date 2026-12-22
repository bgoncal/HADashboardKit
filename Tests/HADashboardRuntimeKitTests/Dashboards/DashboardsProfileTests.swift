import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The profile's leftovers: the sidebar as its editor orders and hides it, and the words of a
/// multi-factor authentication module's set-up, as the frontend's `dialog-edit-sidebar`,
/// `ha-sidebar` and `ha-mfa-module-setup-flow` do them.
struct DashboardsProfileTests {
    private func panel(
        _ urlPath: String,
        component: String,
        title: String?,
        isVisibleByDefault: Bool = true,
        showsInSidebar: Bool = true
    ) -> HADashboardValue {
        .object([
            "url_path": .string(urlPath),
            "component_name": .string(component),
            "title": title.map(HADashboardValue.string) ?? .null,
            "icon": .null,
            "default_visible": .bool(isVisibleByDefault),
            "show_in_sidebar": .bool(showsInSidebar),
        ])
    }

    private var panels: HADashboardValue {
        .object([
            "home": panel("home", component: "home", title: "home"),
            "history": panel("history", component: "history", title: "history"),
            "energy": panel("energy", component: "energy", title: "energy"),
            "map": panel("map", component: "lovelace", title: "Map"),
            "rooms": panel("rooms", component: "lovelace", title: "Rooms"),
            "todo": panel("todo", component: "todo", title: "todo"),
            "calendar": panel("calendar", component: "calendar", title: "calendar"),
            "maintenance": panel(
                "maintenance",
                component: "maintenance",
                title: "maintenance",
                isVisibleByDefault: false
            ),
            "hidden-by-admin": panel(
                "hidden-by-admin",
                component: "lovelace",
                title: "Admin",
                showsInSidebar: false
            ),
            "untitled": panel("untitled", component: "custom", title: nil),
            "config": panel("config", component: "config", title: "config"),
            "profile": panel("profile", component: "profile", title: nil),
            "notfound": panel("notfound", component: "notfound", title: nil),
        ])
    }

    // MARK: - The sidebar

    @Test func withoutAnOrderThePanelsAreInTheFrontendsOwn() {
        let editor = SidebarEditor(panels: panels, userData: nil, defaultPanel: "home")
        // The default panel, the dashboards by title, the built-in panels in their order, the rest
        // by title; never the settings, the profile or what has no title.
        #expect(editor.order == ["home", "map", "rooms", "energy", "history", "calendar", "todo"])
        #expect(editor.hiddenPanels == ["maintenance"])
        #expect(editor.visible.first?.isDefault == true)
        #expect(!editor.isDirty)
        #expect(SidebarEditor.fixedPanels == ["profile", "config", "notfound"])
        #expect(SidebarEditor.builtInOrder == ["energy", "map", "logbook", "history"])
    }

    @Test func theUsersOrderComesFirstAndWhatTheyHidIsHidden() {
        let editor = SidebarEditor(
            panels: panels,
            userData: ["panelOrder": ["todo", "energy", "maintenance"], "hiddenPanels": ["map", "home"]],
            defaultPanel: "home"
        )
        // A panel hidden by default shows once the user placed it; the default panel is never hidden.
        #expect(editor.order == ["todo", "energy", "maintenance", "home", "rooms", "history", "calendar"])
        #expect(editor.hiddenPanels == ["map"])
    }

    @Test func anotherDefaultPanelIsShownEvenWhenItWouldNotBe() {
        let editor = SidebarEditor(panels: panels, userData: nil, defaultPanel: "maintenance")
        #expect(editor.order.first == "maintenance")
        #expect(editor.hiddenPanels.isEmpty)
    }

    @Test func panelsAreMovedHiddenAndShownAgain() throws {
        var editor = SidebarEditor(panels: panels, userData: nil, defaultPanel: "home")
        editor.move(fromOffsets: IndexSet(integer: 6), toOffset: 1)
        #expect(editor.order == ["home", "todo", "map", "rooms", "energy", "history", "calendar"])
        #expect(editor.isDirty)
        editor.move(fromOffsets: IndexSet(integer: 1), toOffset: 7)
        #expect(editor.order == ["home", "map", "rooms", "energy", "history", "calendar", "todo"])
        #expect(!editor.isDirty)
        let map = try #require(editor.visible.first { $0.urlPath == "map" })
        editor.toggle(map)
        #expect(editor.order == ["home", "rooms", "energy", "history", "calendar", "todo"])
        #expect(editor.hiddenPanels == ["maintenance", "map"])
        let maintenance = try #require(editor.hidden.first { $0.urlPath == "maintenance" })
        editor.toggle(maintenance)
        #expect(editor.order.last == "maintenance")
        #expect(editor.hiddenPanels == ["map"])
        // The panel the user opens on stays.
        let home = try #require(editor.visible.first)
        editor.toggle(home)
        #expect(editor.order.first == "home")
        #expect(editor.userData == [
            "panelOrder": ["home", "rooms", "energy", "history", "calendar", "todo", "maintenance"],
            "hiddenPanels": ["map"],
        ])
        #expect(SidebarEditor.resetUserData == .object([:]))
    }

    @Test func theDefaultPanelIsTheUsersEveryonesOrTheOverview() {
        #expect(SidebarEditor.defaultPanel(userCore: nil, systemCore: nil, panels: panels) == "home")
        #expect(SidebarEditor.defaultPanel(
            userCore: ["default_panel": "map"],
            systemCore: ["default_panel": "rooms"],
            panels: panels
        ) == "map")
        let everyones: HADashboardValue = ["default_panel": "rooms"]
        #expect(SidebarEditor.defaultPanel(userCore: [:], systemCore: everyones, panels: panels) == "rooms")
        #expect(
            SidebarEditor.defaultPanel(userCore: ["default_panel": ""], systemCore: nil, panels: panels) == "home"
        )
        // The old overview is only opened on where one is still configured.
        let overview: HADashboardValue = ["default_panel": "lovelace"]
        #expect(SidebarEditor.defaultPanel(userCore: overview, systemCore: nil, panels: panels) == "home")
        let withOverview: HADashboardValue = ["lovelace": ["url_path": "lovelace", "config": ["mode": "storage"]]]
        #expect(
            SidebarEditor.defaultPanel(userCore: ["default_panel": "lovelace"], systemCore: nil, panels: withOverview)
                == "lovelace"
        )
    }

    // MARK: - Multi-factor authentication

    private let words = MFASetupWords(value: [
        "resources": [
            "component.auth.mfa_setup.totp.step.init.title": "Set up two-factor authentication using TOTP",
            "component.auth.mfa_setup.totp.step.init.description":
                "Scan the QR code with your app.\n\n{qr_code}\n\nThen enter the code. Manual setup: **`{code}`**.",
            "component.auth.mfa_setup.totp.step.init.data.code": "Code",
            "component.auth.mfa_setup.totp.error.invalid_code": "Invalid code, please try again.",
            "component.auth.mfa_setup.notify.abort.no_available_service": "No notification services available.",
            "component.auth.mfa_setup.notify.step.setup.description": "A code was sent via **{notify_service}**.",
        ],
    ])

    @Test func theSetUpsWordsAreTheServersByHandlerAndStep() {
        #expect(MFASetupWords.category == "mfa_setup")
        #expect(MFASetupWords.integration == "auth")
        #expect(words.title(handler: "totp", stepId: "init") == "Set up two-factor authentication using TOTP")
        #expect(words.title(handler: "notify", stepId: "init") == nil)
        #expect(words.label(handler: "totp", stepId: "init", field: "code") == "Code")
        #expect(words.label(handler: "totp", stepId: "init", field: "other") == "other")
        #expect(words.error(handler: "totp", code: "invalid_code") == "Invalid code, please try again.")
        #expect(words.error(handler: "totp", code: "nope") == "nope")
        #expect(
            words.abortReason(handler: "notify", reason: "no_available_service")
                == "No notification services available."
        )
        #expect(words.abortReason(handler: "notify", reason: "nope") == nil)
        #expect(MFASetupWords(value: nil).translations.isEmpty)
        // An answer that is the resources themselves is read too.
        #expect(MFASetupWords(value: ["a": "b"]).translations == ["a": "b"])
    }

    @Test func aStepsQRCodeIsDrawnBetweenWhatIsSaidBeforeAndAfterIt() {
        let description = words.description(
            handler: "totp",
            stepId: "init",
            placeholders: ["code": "ABC", "qr_code": "<svg/>", "url": "otpauth://totp/x"]
        )
        #expect(description.before == "Scan the QR code with your app.")
        #expect(description.hasQRCode)
        #expect(description.after == "Then enter the code. Manual setup: **`ABC`**.")
        let plain = words.description(handler: "notify", stepId: "setup", placeholders: ["notify_service": "phone"])
        #expect(plain.before == "A code was sent via **phone**.")
        #expect(!plain.hasQRCode)
        #expect(plain.after == "")
        #expect(words.description(handler: "nope", stepId: "init", placeholders: [:]).before == "")
    }
}
