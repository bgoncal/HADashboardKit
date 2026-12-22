import Foundation

/// What "Add device" on a protocol's integration page does (`protocolIntegrationPicked`).
public enum IntegrationAddDevice: Equatable, Sendable {
    /// The integration is not loaded, or has no entry in use: the frontend says so and offers to
    /// set it up, which starts its config flow.
    case setUp(IntegrationProtocol)
    /// The dialog that adds a Z-Wave device to the network of an entry
    /// (`/config/zwave_js/add?config_entry=<entry id>`).
    case zwaveJS(entryId: String)
    /// The page that searches for Zigbee devices (`/config/zha/add`).
    case zha
    /// The dialog that adds a Matter device (`/config/matter/add`).
    case matter

    /// What the button does, or `nil` for an integration that is no protocol.
    ///
    /// - Parameters:
    ///   - isLoaded: whether the server has the integration loaded (`isComponentLoaded`).
    ///   - entries: the integration's entries; the ones the user disabled do not count.
    public init?(protocol integration: IntegrationProtocol, isLoaded: Bool, entries: [ConfigEntry]) {
        guard integration != .unknown else {
            return nil
        }
        let inUse = entries.filter { $0.domain == integration.rawValue && !$0.isDisabled }
        guard isLoaded, let first = inUse.first else {
            self = .setUp(integration)
            return
        }
        switch integration {
        case .zwaveJS: self = .zwaveJS(entryId: first.entryId)
        case .zha: self = .zha
        case .matter: self = .matter
        case .unknown: return nil
        }
    }

    /// The address the frontend has for what the button opens; `nil` when it asks to set the
    /// integration up first.
    public var address: String? {
        switch self {
        case .setUp: nil
        case let .zwaveJS(entryId): "/config/zwave_js/add?config_entry=\(entryId)"
        case .zha: "/config/zha/add"
        case .matter: "/config/matter/add"
        }
    }

    /// The page of the documentation the question's "supported hardware" link leads to.
    public static func documentationPath(for integration: IntegrationProtocol) -> String? {
        switch integration {
        case .zwaveJS: "/docs/z-wave/controllers"
        case .zha: "/integrations/zha/#known-working-zigbee-radio-modules"
        case .matter: "/integrations/matter"
        case .unknown: nil
        }
    }
}
