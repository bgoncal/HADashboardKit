import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A scene's configuration as the server writes it and the editor changes it.
struct SceneConfigTests {
    /// As a server answers `GET /api/config/scene/config/<id>` (Home Assistant 2026.12.3).
    private let stored: HADashboardValue = [
        "id": "nh_romantic", "name": "Romantic lights", "icon": "mdi:heart",
        "entities": [
            "light.bed_light": ["state": "on", "brightness": 80, "color_temp_kelvin": 2200],
            "light.ceiling_lights": "off",
            "switch.fan": true,
            "sensor.odd": 5,
        ],
        "metadata": ["light.ceiling_lights": ["entity_only": true]],
        "made_up": ["kept": true],
    ]

    @Test func aCopyOfASceneHasNoIdAndSaysItIsADuplicate() {
        let scene = SceneConfig([
            "id": "1700000000003", "name": "Movie night", "icon": "mdi:movie",
            "entities": ["light.ceiling": ["state": "off"]], "metadata": ["light.ceiling": ["entity_only": true]],
        ])
        let copy = SceneConfig(scene.duplicate(suffix: "Duplicate"))
        #expect(copy.id == nil)
        #expect(copy.name == "Movie night (Duplicate)")
        #expect(copy.icon == "mdi:movie")
        #expect(copy.entities == scene.entities)
        #expect(copy.entityOnly == ["light.ceiling"])
    }

    @Test func aSceneIsReadAndWrittenBackWhole() {
        let scene = SceneConfig(stored)
        #expect(scene.value == stored)
        #expect(scene.id == "nh_romantic")
        #expect(scene.name == "Romantic lights")
        #expect(scene.icon == "mdi:heart")
        #expect(scene.entities.keys.sorted() == ["light.bed_light", "light.ceiling_lights", "sensor.odd", "switch.fan"])
        #expect(scene.entityOnly == ["light.ceiling_lights"])
    }

    @Test func anEntitysStateIsTextWhateverTheFileHolds() {
        let scene = SceneConfig(stored)
        #expect(scene.state(of: "light.bed_light") == "on")
        #expect(scene.state(of: "light.ceiling_lights") == "off")
        // An unquoted `on` in a file is a boolean, which the server applies as on.
        #expect(scene.state(of: "switch.fan") == "on")
        #expect(scene.state(of: "sensor.odd") == nil)
        #expect(scene.state(of: "light.missing") == nil)
    }

    @Test func entitiesAreAddedWithTheirStateAndRemovedWithTheirMark() {
        var scene = SceneConfig()
        #expect(scene.value == ["name": "", "entities": .object([:])])
        scene.name = "Movie"
        scene.icon = "mdi:movie"
        let snapshot = SceneConfig.snapshot(state: "on", attributes: ["brightness": 80, "friendly_name": "Ceiling"])
        #expect(snapshot == ["state": "on", "brightness": 80, "friendly_name": "Ceiling"])
        scene.add(entityId: "light.ceiling", state: snapshot, entityOnly: true)
        scene.add(entityId: "light.lamp", state: ["state": "off"], entityOnly: false)
        #expect(scene.value == [
            "name": "Movie", "icon": "mdi:movie",
            "entities": ["light.ceiling": snapshot, "light.lamp": ["state": "off"]],
            "metadata": ["light.ceiling": ["entity_only": true]],
        ])
        scene.remove(entityId: "light.ceiling")
        #expect(scene.value == ["name": "Movie", "icon": "mdi:movie", "entities": ["light.lamp": ["state": "off"]]])
        scene.icon = ""
        #expect(scene.icon == nil)
    }

    @Test func someDomainsAreNotAScenes() {
        #expect(SceneConfig.ignoredDomains.count == 19)
        #expect(SceneConfig.ignoredDomains.isSuperset(of: ["sensor", "binary_sensor", "scene", "script", "zone"]))
        #expect(!SceneConfig.ignoredDomains.contains("light"))
    }
}
