import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a shortcut with no words of its own is called, against `getShortcutCardDefaults`.
@MainActor
struct ShortcutDefaultsTests {
    private func context() -> DashboardContext {
        let context = DashboardContext()
        context.panels = [
            "map": ["component_name": "map", "title": "map", "icon": "mdi:map"],
            "my-house": ["component_name": "lovelace", "title": "My house"],
        ]
        return context
    }

    @Test func itIsCalledByWhatItDoes() {
        let context = context()
        let navigate = HADashboardAction.navigate(path: "/map", replace: false)
        #expect(context.shortcutDefaults(for: navigate) == NavigationPageInfo(label: "Map", icon: "mdi:map"))
        let url = HADashboardAction.url(path: "https://example.com")
        #expect(
            context.shortcutDefaults(for: url)
                == NavigationPageInfo(label: "https://example.com", icon: "mdi:open-in-new")
        )
        #expect(context.shortcutDefaults(for: nil) == NavigationPageInfo(label: "", icon: "mdi:link"))
        #expect(context.shortcutDefaults(for: .toggle) == NavigationPageInfo(label: "", icon: "mdi:link"))
    }

    @Test func aViewIsNamedOnceItsDashboardIsRead() async {
        let context = context()
        var read: [String] = []
        context.loadDashboardConfiguration = { path in
            read.append(path)
            return ["views": [["path": "ground", "title": "Ground floor"]]]
        }
        let view = HADashboardAction.navigate(path: "/my-house/ground", replace: false)
        #expect(context.shortcutDefaults(for: view).label == "My house")
        await context.loadShortcutDefaults(for: view)
        #expect(read == ["my-house"])
        #expect(
            context.shortcutDefaults(for: view) == NavigationPageInfo(label: "Ground floor", icon: "mdi:view-compact")
        )
        await context.loadShortcutDefaults(for: .navigate(path: "/map", replace: false))
        await context.loadShortcutDefaults(for: .toggle)
        #expect(read == ["my-house"])
    }
}
