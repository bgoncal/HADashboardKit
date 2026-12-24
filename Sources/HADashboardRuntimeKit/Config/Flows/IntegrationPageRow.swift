import Foundation

/// A row of the page of a brand or an integration in "Add integration" (`ha-domain-integrations`).
public enum IntegrationPageRow: Identifiable, Equatable, Sendable {
    /// "Add Matter device": a device joins the protocol's network.
    case addDevice(IntegrationProtocol)
    /// One of the brand's integrations.
    case integration(IntegrationDescription)
    /// The integration the page is about, which is set up with its own flow.
    case setUp(IntegrationDescription)

    public var id: String {
        switch self {
        case let .addDevice(integration): "device-\(integration.rawValue)"
        case let .integration(integration): "integration-\(integration.domain)"
        case let .setUp(integration): "set-up-\(integration.domain)"
        }
    }
}
