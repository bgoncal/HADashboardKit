import Foundation

/// A device an integration discovered on a serial port and that waits to be set up.
public struct SerialPortDiscoveryFlow: Equatable, Sendable, Identifiable {
    public var id: String
    public var domain: String

    public init(id: String, domain: String) {
        self.id = id
        self.domain = domain
    }

    public init?(value: HADashboardValue) {
        guard let id = value["flow_id"]?.stringValue, let domain = value["domain"]?.stringValue else {
            return nil
        }
        self.init(id: id, domain: domain)
    }
}
