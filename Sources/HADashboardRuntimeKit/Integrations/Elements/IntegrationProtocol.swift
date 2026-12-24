import Foundation

/// The integrations whose page offers "Add device" (`PROTOCOL_INTEGRATIONS`,
/// `common/integrations/protocolIntegrationPicked.ts`): a device joins their network, rather than
/// being set up as an entry of its own.
public enum IntegrationProtocol: String, CaseIterable, Sendable {
    case zha
    case zwaveJS = "zwave_js"
    case matter
    /// Any other integration, whose page offers no "Add device".
    case unknown

    public init(domain: String?) {
        self = domain.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The protocol a standard of a brand's devices (`iot_standards`) is added through
    /// (`standardToDomain`).
    public init(standard: String) {
        switch standard {
        case "zigbee": self = .zha
        case "zwave": self = .zwaveJS
        default: self.init(domain: standard)
        }
    }

    /// The protocols the frontend lists, without ``unknown``.
    public static let offered: [IntegrationProtocol] = [.zha, .zwaveJS, .matter]

    /// The protocol's name as the frontend writes it in its questions, in every language.
    public var name: String {
        switch self {
        case .zha: "Zigbee"
        case .zwaveJS: "Z-Wave"
        case .matter: "Matter"
        case .unknown: ""
        }
    }
}
