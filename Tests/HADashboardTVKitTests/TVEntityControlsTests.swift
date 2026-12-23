#if os(tvOS)
@testable import HADashboardTVKit
import HAKit
import Testing

@MainActor
struct TVEntityControlsTests {
    private func controls(_ entity: HAEntity) -> [TVEntityControl] {
        let context = TVDashboardPreviewFixtures.context
        return TVEntityControls(
            presenter: context.presenter,
            dashboardStrings: context.strings,
            strings: TVDashboardStrings()
        ).controls(for: entity)
    }

    private func entity(_ id: String, _ state: String, _ attributes: [String: Any] = [:]) -> HAEntity {
        TVDashboardPreviewFixtures.entity(id, state, attributes)
    }

    private func stepper(
        _ id: String,
        in controls: [TVEntityControl]
    ) throws -> (value: String, down: TVEntityControl.Call?, up: TVEntityControl.Call?) {
        let control = try #require(controls.first { $0.id == id })
        guard case let .stepper(value, decrease, increase) = control.kind else {
            throw NotAStepper()
        }
        return (value, decrease, increase)
    }

    private struct NotAStepper: Error {}

    private func call(_ id: String, in controls: [TVEntityControl]) -> TVEntityControl.Call? {
        if case let .button(_, call, _) = controls.first(where: { $0.id == id })?.kind {
            return call
        }
        return nil
    }

    @Test func aLightThatIsOnTurnsOffAndDims() throws {
        let controls = controls(entity("light.a", "on", ["brightness": 153]))
        #expect(call("power", in: controls) == .init(domain: .light, service: .turnOff))
        let brightness = try stepper("brightness", in: controls)
        #expect(brightness.value == "60%")
        #expect(brightness.down == .init(domain: .light, service: .turnOn, data: ["brightness_pct": 50]))
        #expect(brightness.up == .init(domain: .light, service: .turnOn, data: ["brightness_pct": 70]))
    }

    @Test func aLightIsNeverDimmedToNothing() throws {
        let low = try stepper("brightness", in: controls(entity("light.a", "on", ["brightness": 13])))
        #expect(low.down == .init(domain: .light, service: .turnOn, data: ["brightness_pct": 1]))
        let lowest = try stepper("brightness", in: controls(entity("light.a", "on", ["brightness": 1])))
        #expect(lowest.down == nil)
    }

    @Test func aLightThatIsOffOnlyTurnsOn() {
        let controls = controls(entity("light.a", "off"))
        #expect(controls.map(\.id) == ["power"])
        #expect(call("power", in: controls) == .init(domain: .light, service: .turnOn))
    }

    @Test func aThermostatStopsAtItsLimits() throws {
        let controls = controls(entity("climate.a", "heat", [
            "temperature": 30, "min_temp": 7, "max_temp": 30, "target_temp_step": 1, "hvac_modes": ["off", "heat"],
        ]))
        let temperature = try stepper("temperature", in: controls)
        #expect(temperature.up == nil)
        #expect(temperature.down == .init(domain: .climate, service: .setTemperature, data: ["temperature": 29]))
        #expect(call("mode-off", in: controls) == .init(
            domain: .climate, service: .setHvacMode, data: ["hvac_mode": "off"]
        ))
    }

    @Test func aPlayerOffersWhatItCanDo() throws {
        let controls = try controls(#require(TVDashboardPreviewFixtures.entities.first {
            $0.entityId == "media_player.speaker"
        }))
        #expect(controls.map(\.id) == ["playback", "media_previous_track", "media_next_track", "volume"])
        let volume = try stepper("volume", in: controls)
        #expect(volume.up == .init(domain: .mediaPlayer, service: .volumeSet, data: ["volume_level": 0.45]))
    }

    /// Focus is on a control by its id: were play and pause two, it would leave the one that goes.
    @Test func playAndPauseAreOneButton() {
        let features = 1 | 16384 | 128 | 256
        func ids(_ state: String) -> [String] {
            controls(entity("media_player.a", state, ["supported_features": features])).map(\.id)
        }
        #expect(ids("playing") == ["playback", "turn_off"])
        #expect(ids("paused") == ["playback", "turn_off"])
    }

    @Test func aCoverOpensStopsAndCloses() {
        let controls = controls(entity("cover.a", "open", ["current_position": 60]))
        #expect(controls.map(\.id) == ["open", "stop", "close", "position"])
    }

    @Test func aSelectMarksItsChoice() {
        let controls = controls(entity("select.a", "eco", ["options": ["eco", "boost"]]))
        #expect(controls.map(\.id) == ["eco", "boost"])
        guard case let .button(_, _, isOn) = controls[0].kind else {
            Issue.record("not a button")
            return
        }
        #expect(isOn)
    }

    @Test(arguments: ["light.a", "lock.a", "cover.a", "media_player.a", "climate.a"])
    func nothingIsOfferedWhileUnavailable(id: String) {
        #expect(controls(entity(id, "unavailable")).isEmpty)
    }

    @Test func aSensorIsOnlyRead() {
        #expect(controls(entity("sensor.a", "12")).isEmpty)
    }
}
#endif
