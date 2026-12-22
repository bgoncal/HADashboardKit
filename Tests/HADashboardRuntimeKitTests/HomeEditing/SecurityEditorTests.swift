import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The security summary's editor against `dialog-edit-security` and `security-alerts-editor`:
/// what it starts with and exactly what it saves.
struct SecurityEditorTests {
    private let saved: HADashboardValue = [
        "favorite_entities": ["lock.front", "camera.door"],
        "alert_entities": [
            ["entity": "binary_sensor.smoke"],
            ["note": "no entity"],
            ["entity": "lock.front", "severity": "alert", "future": 1],
        ],
        "hidden": ["lock.shed"],
    ]

    @Test func nothingSavedStartsEmptyAndSavesNothing() {
        let editor = SecurityEditor(config: nil)
        #expect(editor.favoriteEntities.isEmpty)
        #expect(editor.alertEntities.isEmpty)
        #expect(!editor.isDirty)
        #expect(editor.savedConfig == [:])
    }

    @Test func whatWasSavedIsReadAndSavedBackUntouched() {
        let editor = SecurityEditor(config: saved)
        #expect(editor.favoriteEntities == ["lock.front", "camera.door"])
        #expect(editor.alerts.map(\.index) == [0, 2])
        #expect(editor.alerts.map(\.alert) == [
            SecurityAlertEntity(entity: "binary_sensor.smoke"),
            SecurityAlertEntity(entity: "lock.front", severity: .alert),
        ])
        #expect(editor.alertEntityIds == ["binary_sensor.smoke", "lock.front"])
        #expect(!editor.isDirty)
        #expect(editor.savedConfig == saved)
    }

    @Test func onlyTheListThatChangedIsWritten() {
        // An empty list that was saved stays as it was while the other list changes.
        var editor = SecurityEditor(config: ["favorite_entities": [], "hidden": ["lock.shed"]])
        editor.addAlert("lock.front")
        editor.addAlert("lock.front")
        editor.addAlert("")
        #expect(editor.isDirty)
        #expect(editor.savedConfig == [
            "favorite_entities": [], "hidden": ["lock.shed"], "alert_entities": [["entity": "lock.front"]],
        ])
    }

    @Test func aListLeftEmptyIsNotWritten() {
        var editor = SecurityEditor(config: saved)
        editor.removeFavorite(at: 0)
        editor.removeFavorite(at: 0)
        editor.removeFavorite(at: 3)
        editor.removeAlert(at: 2)
        editor.removeAlert(at: 1)
        editor.removeAlert(at: 0)
        editor.removeAlert(at: 0)
        #expect(editor.savedConfig == ["hidden": ["lock.shed"]])
    }

    @Test func favoritesAreAddedOnceAndMoved() {
        var editor = SecurityEditor(config: saved)
        editor.addFavorite("lock.front")
        editor.addFavorite("")
        editor.addFavorite("alarm_control_panel.home")
        editor.moveFavorites(fromOffsets: [2], toOffset: 0)
        #expect(editor.savedConfig["favorite_entities"] == ["alarm_control_panel.home", "lock.front", "camera.door"])
        // The alerts were not touched.
        #expect(editor.savedConfig["alert_entities"] == saved["alert_entities"])
    }

    @Test func anAlertsSeverityIsSetAndTheAlertsMoved() {
        var editor = SecurityEditor(config: saved)
        editor.setSeverity(.warning, at: 0)
        editor.setSeverity(.warning, at: 2)
        editor.setSeverity(.unknown, at: 2)
        editor.setSeverity(.alert, at: 9)
        #expect(editor.alertEntities[0] == ["entity": "binary_sensor.smoke", "severity": "warning"])
        // What the alert was saved with stays.
        #expect(editor.alertEntities[2] == ["entity": "lock.front", "severity": "warning", "future": 1])
        editor.moveAlerts(fromOffsets: [1], toOffset: 0)
        #expect(editor.alertEntityIds == ["lock.front", "binary_sensor.smoke"])
        // The item with no row kept its place.
        #expect(editor.alertEntities[1] == ["note": "no entity"])
    }

    @Test func onlySomeKindsOfEntityAlert() {
        #expect(SecurityAlertDomain.allCases.map(\.rawValue) == [
            "alarm_control_panel", "binary_sensor", "cover", "lock", "unknown",
        ])
        #expect(SecurityAlertDomain(entityId: "cover.garage") == .cover)
        #expect(SecurityAlertDomain(entityId: "alarm_control_panel.home") == .alarmControlPanel)
        #expect(SecurityAlertDomain(entityId: "camera.door") == .unknown)
        #expect(SecurityAlertDomain(entityId: "") == .unknown)
    }

    @Test func theWordsAreTheFrontends() {
        let strings = HomeEditingStrings()
        #expect(strings.securityEditorTitle == "Edit security and safety page")
        #expect(strings.securitySaveFailed == "Failed to save security and safety page configuration")
        #expect(strings.securityLoadFailed == "Failed to load security and safety page configuration")
    }
}
