import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The home dashboard's editor against `dialog-edit-home`, `home-shortcuts-editor` and
/// `dialog-edit-shortcut`: what it starts with and exactly what it saves.
struct HomeEditorTests {
    private let saved: HADashboardValue = [
        "favorite_entities": ["light.kitchen", "camera.door"],
        "welcome_banner_dismissed": true,
        "hide_welcome_message": true,
        "shortcuts": [
            ["type": "summary", "key": "climate", "hidden": true],
            ["type": "custom", "path": "/map", "label": "Map"],
            ["type": "summary", "key": "gone"],
            ["type": "summary", "key": "climate"],
        ],
        "future_key": 3,
    ]

    @Test func nothingSavedStartsWithTheDefaults() {
        let editor = HomeEditor(config: nil)
        #expect(editor.favoriteEntities.isEmpty)
        #expect(editor.showsSuggestedEntities)
        #expect(editor.showsWelcomeMessage)
        #expect(editor.shortcuts.isEmpty)
        #expect(!editor.isDirty)
        // With nothing changed nothing is written, not even the resolved summaries.
        #expect(editor.savedConfig == [:])
        #expect(HomeEditor(config: .null).savedConfig == [:])
    }

    @Test func whatWasSavedIsReadAndSavedBackUntouched() {
        let editor = HomeEditor(config: saved)
        #expect(editor.favoriteEntities == ["light.kitchen", "camera.door"])
        #expect(editor.showsSuggestedEntities)
        #expect(!editor.showsWelcomeMessage)
        #expect(!editor.isDirty)
        #expect(editor.savedConfig == saved)
    }

    @Test func aSettingAtItsDefaultIsNotWritten() {
        var editor = HomeEditor(config: saved)
        editor.showsWelcomeMessage = true
        editor.showsSuggestedEntities = false
        editor.removeFavorite(at: 0)
        editor.removeFavorite(at: 0)
        editor.removeFavorite(at: 5)
        #expect(editor.isDirty)
        let config = editor.savedConfig
        #expect(config["favorite_entities"] == nil)
        #expect(config["hide_welcome_message"] == nil)
        #expect(config["hide_suggested_entities"] == true)
        // What the editor does not know is kept.
        #expect(config["welcome_banner_dismissed"] == true)
        #expect(config["future_key"] == 3)
        #expect(config["shortcuts"] == saved["shortcuts"])
    }

    @Test func favoritesAreAddedOnceMovedAndCounted() {
        var editor = HomeEditor(config: saved)
        editor.addFavorite("light.kitchen")
        editor.addFavorite("")
        editor.addFavorite("switch.fan")
        #expect(editor.favoriteEntities == ["light.kitchen", "camera.door", "switch.fan"])
        editor.moveFavorites(fromOffsets: [2], toOffset: 0)
        #expect(editor.favoriteEntities == ["switch.fan", "light.kitchen", "camera.door"])
        editor.moveFavorites(fromOffsets: [0], toOffset: 3)
        #expect(editor.favoriteEntities == ["light.kitchen", "camera.door", "switch.fan"])
        // A camera takes two slots.
        #expect(editor.favoriteCardsSize == 4)
        #expect(!editor.favoritesAreFull)
        for index in 0 ..< 4 {
            editor.addFavorite("sensor.s\(index)")
        }
        #expect(editor.favoriteCardsSize == HomeEditor.suggestedEntitiesCap)
        #expect(editor.favoritesAreFull)
    }

    @Test func theListIsResolvedAsTheFrontendResolvesIt() {
        let editor = HomeEditor(config: saved)
        #expect(editor.resolvedShortcuts == [
            ["type": "summary", "key": "climate", "hidden": true],
            ["type": "custom", "path": "/map", "label": "Map"],
            ["type": "summary", "key": "light"],
            ["type": "summary", "key": "security"],
            ["type": "summary", "key": "media_players"],
            ["type": "summary", "key": "maintenance"],
            ["type": "summary", "key": "weather"],
            ["type": "summary", "key": "energy"],
        ])
        #expect(editor.rows.map(\.shortcut.id) == [
            "summary:climate", "custom:/map", "summary:light", "summary:security", "summary:media_players",
            "summary:maintenance", "summary:weather", "summary:energy",
        ])
        #expect(editor.rows.first?.shortcut == .summary(.climate, isHidden: true))
        #expect(editor.customPaths == ["/map"])
    }

    @Test func aSummaryIsHiddenAndShownAndTheResolvedListIsSaved() {
        var editor = HomeEditor(config: nil)
        editor.setSummary(.weather, isShown: false)
        #expect(editor.isDirty)
        #expect(editor.savedConfig == [
            "shortcuts": [
                ["type": "summary", "key": "light"],
                ["type": "summary", "key": "climate"],
                ["type": "summary", "key": "security"],
                ["type": "summary", "key": "media_players"],
                ["type": "summary", "key": "maintenance"],
                ["type": "summary", "key": "weather", "hidden": true],
                ["type": "summary", "key": "energy"],
            ],
        ])
        editor.setSummary(.weather, isShown: true)
        #expect(editor.resolvedShortcuts[5] == ["type": "summary", "key": "weather"])
    }

    @Test func aLinkIsAddedOnceEditedMovedAndRemoved() {
        var editor = HomeEditor(config: saved)
        editor.addShortcut(path: "/map")
        #expect(!editor.isDirty)
        editor.addShortcut(path: "")
        editor.addShortcut(path: "/energy")
        #expect(editor.resolvedShortcuts.last == ["type": "custom", "path": "/energy"])
        editor.replaceShortcut(
            at: 8,
            with: HomeCustomShortcut(path: "/energy", label: "Power", icon: "", color: "amber")
        )
        #expect(editor.resolvedShortcuts.last == [
            "type": "custom", "path": "/energy", "label": "Power", "color": "amber",
        ])
        editor.replaceShortcut(at: 40, with: HomeCustomShortcut(path: "/nowhere"))
        editor.moveShortcuts(fromOffsets: [8], toOffset: 0)
        #expect(editor.rows.map(\.shortcut.id).prefix(3) == ["custom:/energy", "summary:climate", "custom:/map"])
        editor.removeShortcut(at: 2)
        editor.removeShortcut(at: 40)
        #expect(editor.customPaths == ["/energy"])
        #expect(editor.savedConfig["shortcuts"]?.arrayValue?.count == 8)
    }

    @Test func aLinkIsReadFromWhatWasSaved() {
        #expect(
            HomeCustomShortcut(["type": "custom", "path": "/map", "icon": "mdi:map", "color": "red"])
                == HomeCustomShortcut(path: "/map", icon: "mdi:map", color: "red")
        )
        #expect(HomeCustomShortcut(["type": "summary", "key": "light"]) == nil)
        #expect(HomeCustomShortcut(["type": "custom"]) == nil)
        #expect(HomeEditorShortcut(["type": "summary", "key": "gone"]) == nil)
        #expect(HomeEditorShortcut(["type": "other"]) == nil)
        #expect(HomeEditorShortcut(["type": "custom", "path": "/a"]) == .custom(HomeCustomShortcut(path: "/a")))
    }

    @Test func rowsMoveAsTheSystemMovesThem() {
        #expect(HomeEditor.moved(["a", "b", "c", "d"], fromOffsets: [0], toOffset: 2) == ["b", "a", "c", "d"])
        #expect(HomeEditor.moved(["a", "b", "c", "d"], fromOffsets: [3], toOffset: 1) == ["a", "d", "b", "c"])
        #expect(HomeEditor.moved(["a", "b", "c", "d"], fromOffsets: [1, 2], toOffset: 4) == ["a", "d", "b", "c"])
    }
}
