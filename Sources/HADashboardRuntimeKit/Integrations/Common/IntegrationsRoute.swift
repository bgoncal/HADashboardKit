import Foundation

/// Every address of the connectivity list and the integrations' panels: the list itself, and each
/// protocol's own pages under its name. A host that takes only some of the protocols drops the
/// others' cases.
public enum IntegrationsRoute: Hashable, Sendable {
    /// `/config/connectivity`: the list of the protocols the server has.
    case connectivity
    case zha(ZHARoute)
    case zwaveJS(ZWaveJSRoute)
    case matter(MatterRoute)
    case thread(ThreadRoute)
    case bluetooth(BluetoothRoute)
    case mqtt(MQTTRoute)
    case lorawan(LoRaWANRoute)
    case infrared(InfraredRoute)
    case radioFrequency(RadioFrequencyRoute)
    case serial(SerialRoute)
    case modbus(ModbusRoute)

    /// The page at an address as the frontend writes it, with the query the page reads
    /// (`/config/zwave_js/node_config/abc?config_entry=123`). `nil` for an address that is none
    /// of these pages.
    public init?(address: String) {
        let parsed = IntegrationAddress(address)
        if parsed.components == ["config", "connectivity"] {
            self = .connectivity
            return
        }
        if let route = ZHARoute(address: parsed) {
            self = .zha(route)
            return
        }
        if let route = ZWaveJSRoute(address: parsed) {
            self = .zwaveJS(route)
            return
        }
        if let route = MatterRoute(address: parsed) {
            self = .matter(route)
            return
        }
        if let route = ThreadRoute(address: parsed) {
            self = .thread(route)
            return
        }
        if let route = BluetoothRoute(address: parsed) {
            self = .bluetooth(route)
            return
        }
        if let route = MQTTRoute(address: parsed) {
            self = .mqtt(route)
            return
        }
        if let route = LoRaWANRoute(address: parsed) {
            self = .lorawan(route)
            return
        }
        if let route = InfraredRoute(address: parsed) {
            self = .infrared(route)
            return
        }
        if let route = RadioFrequencyRoute(address: parsed) {
            self = .radioFrequency(route)
            return
        }
        if let route = SerialRoute(address: parsed) {
            self = .serial(route)
            return
        }
        if let route = ModbusRoute(address: parsed) {
            self = .modbus(route)
            return
        }
        return nil
    }

    /// The page's address on the server.
    public var address: String {
        switch self {
        case .connectivity: "/config/connectivity"
        case let .zha(route): route.address
        case let .zwaveJS(route): route.address
        case let .matter(route): route.address
        case let .thread(route): route.address
        case let .bluetooth(route): route.address
        case let .mqtt(route): route.address
        case let .lorawan(route): route.address
        case let .infrared(route): route.address
        case let .radioFrequency(route): route.address
        case let .serial(route): route.address
        case let .modbus(route): route.address
        }
    }
}
