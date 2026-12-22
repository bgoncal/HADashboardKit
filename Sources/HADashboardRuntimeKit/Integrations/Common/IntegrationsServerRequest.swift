import Foundation

/// What the integrations' panels read from the server or ask it to do: each protocol's own
/// requests, under its name. A host that takes only some of the protocols drops the others' cases.
public enum IntegrationsServerRequest: IntegrationPanelRequest {
    case common(IntegrationsCommonServerRequest)
    case zha(ZHAServerRequest)
    case zwaveJS(ZWaveJSServerRequest)
    case matter(MatterServerRequest)
    case thread(ThreadServerRequest)
    case bluetooth(BluetoothServerRequest)
    case mqtt(MQTTServerRequest)
    case lorawan(LoRaWANServerRequest)
    case infrared(InfraredServerRequest)
    case radioFrequency(RadioFrequencyServerRequest)
    case serial(SerialServerRequest)
    case modbus(ModbusServerRequest)

    public var message: IntegrationServerMessage {
        switch self {
        case let .common(request): request.message
        case let .zha(request): request.message
        case let .zwaveJS(request): request.message
        case let .matter(request): request.message
        case let .thread(request): request.message
        case let .bluetooth(request): request.message
        case let .mqtt(request): request.message
        case let .lorawan(request): request.message
        case let .infrared(request): request.message
        case let .radioFrequency(request): request.message
        case let .serial(request): request.message
        case let .modbus(request): request.message
        }
    }

    public var changesServer: Bool {
        switch self {
        case let .common(request): request.changesServer
        case let .zha(request): request.changesServer
        case let .zwaveJS(request): request.changesServer
        case let .matter(request): request.changesServer
        case let .thread(request): request.changesServer
        case let .bluetooth(request): request.changesServer
        case let .mqtt(request): request.changesServer
        case let .lorawan(request): request.changesServer
        case let .infrared(request): request.changesServer
        case let .radioFrequency(request): request.changesServer
        case let .serial(request): request.changesServer
        case let .modbus(request): request.changesServer
        }
    }

    public var isDestructive: Bool {
        switch self {
        case let .common(request): request.isDestructive
        case let .zha(request): request.isDestructive
        case let .zwaveJS(request): request.isDestructive
        case let .matter(request): request.isDestructive
        case let .thread(request): request.isDestructive
        case let .bluetooth(request): request.isDestructive
        case let .mqtt(request): request.isDestructive
        case let .lorawan(request): request.isDestructive
        case let .infrared(request): request.isDestructive
        case let .radioFrequency(request): request.isDestructive
        case let .serial(request): request.isDestructive
        case let .modbus(request): request.isDestructive
        }
    }
}
