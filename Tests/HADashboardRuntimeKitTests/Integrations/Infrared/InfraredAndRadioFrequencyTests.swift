import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The infrared and radio frequency panels (`src/data/infrared.ts`, `src/data/radio_frequency.ts`).
struct InfraredAndRadioFrequencyTests {
    @Test(arguments: [
        ("/config/infrared", InfraredRoute.dashboard), ("/config/infrared/dashboard", .dashboard),
        ("/config/infrared/devices", .devices),
    ])
    func anInfraredAddressIsRead(_ address: String, _ route: InfraredRoute) {
        #expect(InfraredRoute(address: address) == route)
        #expect(IntegrationsRoute(address: address) == .infrared(route))
        #expect(InfraredRoute(address: route.address) == route)
    }

    @Test(arguments: [
        ("/config/radio-frequency", RadioFrequencyRoute.dashboard),
        ("/config/radio-frequency/dashboard", .dashboard), ("/config/radio-frequency/devices", .devices),
    ])
    func aRadioFrequencyAddressIsRead(_ address: String, _ route: RadioFrequencyRoute) {
        #expect(RadioFrequencyRoute(address: address) == route)
        #expect(IntegrationsRoute(address: address) == .radioFrequency(route))
        #expect(RadioFrequencyRoute(address: route.address) == route)
        #expect(RadioFrequencyRoute(address: "/config/radio_frequency") == nil)
    }

    @Test func theVocabulariesAreTheFrontends() {
        #expect(InfraredDeviceType.allCases.map(\.rawValue) == ["emitter", "receiver", "both"])
        #expect(InfraredStatus.allCases.map(\.rawValue) == ["online", "warning", "offline"])
        #expect(RadioFrequencyDeviceType.allCases.map(\.rawValue) == ["transmitter", "receiver"])
    }

    @Test func infraredEntitiesAreGroupedByDevice() {
        let devices = InfraredDevice.devices(from: [
            InfraredProxy(
                entityId: "infrared.tv_emitter", deviceId: "d1", name: "Emitter", deviceClass: "emitter",
                state: "2026-12-22T10:00:00+00:00"
            ),
            InfraredProxy(
                entityId: "infrared.tv_receiver", deviceId: "d1", name: "Receiver", deviceClass: "receiver",
                state: "2026-12-22T11:00:00+00:00"
            ),
            InfraredProxy(entityId: "infrared.blaster", name: "Blaster", deviceClass: "emitter", state: "unavailable"),
            InfraredProxy(entityId: "infrared.odd", deviceId: "d2", name: "Odd", deviceClass: "other", state: "unknown"),
            InfraredProxy(entityId: "light.lamp", deviceId: "d3", name: "Lamp", deviceClass: "emitter", state: "on"),
            InfraredProxy(entityId: "infrared.stateless", deviceId: "d4", name: "None", deviceClass: "emitter", state: nil),
        ]) { $0 == "d1" ? "Living room proxy" : nil }
        #expect(devices.map(\.id) == ["d1", "infrared.blaster"])
        #expect(devices[0].name == "Living room proxy")
        #expect(devices[0].type == .both)
        #expect(devices[0].isOnline)
        #expect(devices[0].lastUsed == ISO8601DateFormatter().date(from: "2026-12-22T11:00:00+00:00"))
        #expect(devices[0].entityIds == ["infrared.tv_emitter", "infrared.tv_receiver"])
        #expect(devices[1].name == "Blaster")
        #expect(devices[1].type == .emitter)
        #expect(!devices[1].isOnline)
        #expect(devices[1].lastUsed == nil)
        #expect(InfraredDevice.status(of: devices) == .warning)
        #expect(InfraredDevice.status(of: []) == .offline)
        #expect(InfraredDevice.status(of: [devices[0]]) == .online)
    }

    @Test func theRadioFrequencyListIsOneRequest() {
        let request = RadioFrequencyServerRequest.list
        #expect(request.message.webSocketMessage == ["type": "radio_frequency/list"])
        #expect(!request.changesServer)
        #expect(!IntegrationsServerRequest.radioFrequency(.list).isDestructive)
    }

    @Test func transmittersComeBeforeReceivers() {
        let devices = RadioFrequencyDevice.list(from: [
            "receivers": [[
                "entity_id": "radio_frequency.rx", "device_id": "d1", "config_entry_id": "e1",
                "supported_frequency_ranges": [[433_050_000, 434_790_000]], "supported_modulations": ["ook"],
            ]],
            "transmitters": [[
                "entity_id": "radio_frequency.tx",
                "supported_frequency_ranges": [[433_920_000, 433_920_000], [868_000_000, 870_000_000]],
                "supported_modulations": ["ook", "fsk"],
            ]],
        ])
        #expect(devices.map(\.entityId) == ["radio_frequency.tx", "radio_frequency.rx"])
        #expect(devices.map(\.type) == [.transmitter, .receiver])
        #expect(devices[0].modulations == ["ook", "fsk"])
        let locale = Locale(identifier: "en_US")
        #expect(devices[0].formattedFrequencies(locale: locale) == "433.92 MHz, 868 MHz – 870 MHz")
        #expect(devices[1].formattedFrequencies(locale: locale) == "433.05 MHz – 434.79 MHz")
    }

    @Test func aFrequencyIsWrittenInItsLargestUnit() {
        let locale = Locale(identifier: "en_US")
        #expect(RadioFrequencyDevice.formatted(frequency: 2_400_000_000, locale: locale) == "2.4 GHz")
        #expect(RadioFrequencyDevice.formatted(frequency: 433_920_000, locale: locale) == "433.92 MHz")
        #expect(RadioFrequencyDevice.formatted(frequency: 125_000, locale: locale) == "125 kHz")
        #expect(RadioFrequencyDevice.formatted(frequency: 50, locale: locale) == "50 Hz")
        #expect(RadioFrequencyDevice.formatted(frequency: 0, locale: locale) == "0 Hz")
        #expect(RadioFrequencyDevice.formatted(frequency: 433_921_234, locale: locale) == "433.921 MHz")
    }
}
