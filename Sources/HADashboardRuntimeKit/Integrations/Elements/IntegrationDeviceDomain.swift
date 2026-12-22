import Foundation

/// The integrations that add something of their own to a device's page
/// (`panels/config/devices/device-detail/integration-elements`), in the order the page asks them
/// for their actions (`_getDeviceActions`).
public enum IntegrationDeviceDomain: String, CaseIterable, Sendable {
    case mqtt
    case zha
    case zwaveJS = "zwave_js"
    case matter
    /// An integration that adds nothing here (ESPHome's and LoRaWAN's elements have no native
    /// version).
    case unknown

    public init(domain: String?) {
        self = domain.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// Those of a device's integrations that add something to its page, in the page's order, each
    /// once.
    public static func elements(of domains: [String]) -> [IntegrationDeviceDomain] {
        allCases.filter { $0 != .unknown && domains.contains($0.rawValue) }
    }
}
