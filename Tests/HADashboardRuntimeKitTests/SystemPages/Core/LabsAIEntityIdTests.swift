import Foundation
import HADashboardRuntimeKit
import Testing

/// The labs', AI tasks' and entity id format's models and requests, against `data/labs.ts`,
/// `data/ai_task.ts`, `ai-task-pref.ts` and `ha-config-entity-id-format.ts`.
@Suite
struct LabsAIEntityIdTests {
    @Test
    func labFeatures() {
        let features = LabPreviewFeature.features(in: [
            "features": [
                ["preview_feature": "winter_mode", "domain": "frontend", "enabled": false, "is_built_in": true],
                [
                    "preview_feature": "snapshots",
                    "domain": "zha",
                    "enabled": true,
                    "is_built_in": false,
                    "feedback_url": "https://example.com/feedback",
                    "learn_more_url": "",
                    "report_issue_url": "javascript:alert(1)",
                ],
                ["preview_feature": "two_way_audio", "domain": "camera", "enabled": false, "is_built_in": true],
                ["domain": "nameless"],
            ],
        ])
        #expect(features.map(\.id) == ["frontend.winter_mode", "zha.snapshots", "camera.two_way_audio"])
        #expect(features[1].isEnabled)
        #expect(!features[1].isBuiltIn)
        #expect(features[1].feedbackURL == "https://example.com/feedback")
        #expect(features[1].learnMoreURL == nil)
        #expect(features[1].reportIssueURL == nil)
        let sorted = LabPreviewFeature.sorted(features) { ["zha": "Zigbee", "camera": "Camera"][$0] ?? $0 }
        #expect(sorted.map(\.domain) == ["camera", "zha", "frontend"])
    }

    @Test
    func theTranslationsOfThePreviewFeatures() {
        let call = SystemPagesServerRequest.previewFeatureTranslations(language: "en").call
        #expect(call == .read("frontend/get_translations", ["language": "en", "category": "preview_features"]))
    }

    @Test
    func aiTaskPreferences() {
        var preferences = AITaskPreferences(value: [
            "gen_data_entity_id": "ai_task.one",
            "allow_automatic_evaluation": true,
        ])
        #expect(preferences[.genData] == "ai_task.one")
        #expect(preferences[.genImage] == nil)
        #expect(preferences.allowAutomaticEvaluation)
        preferences[.evaluate] = "ai_task.two"
        #expect(preferences.evaluateEntityId == "ai_task.two")
        #expect(AITaskPreference.allCases.map(\.rawValue)
            == ["gen_data_entity_id", "gen_image_entity_id", "evaluate_entity_id"])
        #expect(AITaskPreference.genData.offers(entityId: "ai_task.one", supportedFeatures: 1))
        #expect(!AITaskPreference.genImage.offers(entityId: "ai_task.one", supportedFeatures: 1))
        #expect(AITaskPreference.genImage.offers(entityId: "ai_task.one", supportedFeatures: 5))
        #expect(AITaskPreference.evaluate.offers(entityId: "ai_task.one", supportedFeatures: 8))
        #expect(!AITaskPreference.genData.offers(entityId: "conversation.one", supportedFeatures: 1))
        let update = AITaskPreferencesUpdate(entities: [.genData: nil, .genImage: "ai_task.two"])
        #expect(update.value == .object(["gen_data_entity_id": .null, "gen_image_entity_id": "ai_task.two"]))
        #expect(AITaskPreferencesUpdate().isEmpty)
    }

    @Test
    func entityIdFormat() {
        #expect(EntityIdPart.allCases.map(\.rawValue)
            == ["floor", "area", "parent_device", "device", "entity", "unknown"])
        #expect(EntityIdPart.defaultFormat == [.area, .parentDevice, .device, .entity])
        let parts = EntityIdPart.format(in: ["entity_id_parts": ["floor", "entity", "room"]])
        #expect(parts == [.floor, .entity, .unknown])
        #expect(EntityIdPart.format(in: .object(["entity_id_parts": .null])) == EntityIdPart.defaultFormat)
        let example = EntityIdExample(name: "Power strip", parts: [
            .floor: "First floor", .area: "Office", .parentDevice: "Power strip", .device: "Outlet 1",
            .entity: "Power",
        ])
        #expect(example.fullName(format: EntityIdPart.defaultFormat) == "Office Power strip Outlet 1 Power")
        #expect(example.fullName(format: [.entity, .floor]) == "Power First floor")
        #expect(example.listedParts == [.floor, .area, .parentDevice, .device, .entity])
        let thermostat = EntityIdExample(name: "Thermostat", parts: [.area: "Living room", .entity: "Temperature"])
        #expect(thermostat.fullName(format: EntityIdPart.defaultFormat) == "Living room Temperature")
        #expect(thermostat.listedParts == [.area, .entity])
        #expect(EntityIdExample.domain == "sensor")
    }
}
