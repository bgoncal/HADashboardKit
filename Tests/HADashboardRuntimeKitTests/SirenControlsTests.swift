@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// What a siren can be set to before it sounds: `ha-more-info-siren-advanced-controls`.
struct SirenControlsTests {
    @Test func tonesAListNamesThemselves() throws {
        let siren = try #require(Fixtures.entity("siren.hall", "off", [
            "supported_features": SirenControls.tonesFeature,
            "available_tones": ["fire", "doorbell"],
        ]))
        let controls = SirenControls(entity: siren)
        #expect(controls == SirenControls(
            tones: [.init(id: "fire", name: "fire"), .init(id: "doorbell", name: "doorbell")],
            setsVolume: false,
            setsDuration: false
        ))
        #expect(controls.hasAdvancedControls)
    }

    @Test func tonesADictionaryNamesByIdInTheOrderOfItsKeys() throws {
        let siren = try #require(Fixtures.entity("siren.hall", "off", [
            "supported_features": SirenControls.tonesFeature | SirenControls.volumeFeature,
            "available_tones": ["2": "Doorbell", "1": "Fire", "chime": "Chime"],
        ]))
        #expect(SirenControls(entity: siren) == SirenControls(
            tones: [.init(id: "1", name: "Fire"), .init(id: "2", name: "Doorbell"), .init(id: "chime", name: "Chime")],
            setsVolume: true,
            setsDuration: false
        ))
    }

    @Test func tonesNeedTheFeatureAndAVolumeOrADurationOnlyTheirs() throws {
        let tonesWithoutFeature = try #require(Fixtures.entity("siren.hall", "off", [
            "supported_features": SirenControls.durationFeature,
            "available_tones": ["fire"],
        ]))
        #expect(SirenControls(entity: tonesWithoutFeature) == SirenControls(
            tones: [],
            setsVolume: false,
            setsDuration: true
        ))
        let plain = try #require(Fixtures.entity("siren.hall", "off", ["supported_features": 3]))
        #expect(!SirenControls(entity: plain).hasAdvancedControls)
    }

    @Test func turningOnSendsOnlyWhatWasSet() {
        #expect(SirenControls.turnOnData(tone: nil, volume: nil, duration: nil).isEmpty)
        #expect(SirenControls.turnOnData(tone: "fire", volume: 0.8, duration: 30) == [
            "tone": .string("fire"),
            "volume_level": .number(0.8),
            "duration": .number(30),
        ])
    }
}
