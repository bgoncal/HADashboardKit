import Foundation

/// The integration that set each device up, whose icon stands for it: the one of the main entry of
/// the registry's device.
public struct LoRaWANDeviceDomains: Equatable, Sendable {
    private var domains: [String: String] = [:]

    public init() {}

    public init(devices: [ConfigDevice], entries: [ConfigEntry]) {
        let domainByEntry = Dictionary(entries.map { ($0.entryId, $0.domain) }) { first, _ in first }
        for device in devices {
            domains[device.id] = device.primaryConfigEntry.flatMap { domainByEntry[$0] }
        }
    }

    public subscript(device: LoRaWANDevice) -> String? {
        device.deviceId.flatMap { domains[$0] }
    }
}
