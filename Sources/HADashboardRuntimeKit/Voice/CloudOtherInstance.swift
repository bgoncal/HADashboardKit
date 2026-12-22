import Foundation

/// The other Home Assistant that is signed in to the account (`CloudAlreadyConnectedParams.details`),
/// which `/api/cloud/login` names in the message of its `alreadyconnectederror`, as JSON.
public struct CloudOtherInstance: Equatable, Sendable {
    public var remoteIPAddress: String?
    public var connectedAt: Date?
    public var name: String?
    public var version: String?

    public init(remoteIPAddress: String? = nil, connectedAt: Date? = nil, name: String? = nil, version: String? = nil) {
        self.remoteIPAddress = remoteIPAddress
        self.connectedAt = connectedAt
        self.name = name
        self.version = version
    }

    public init(value: HADashboardValue) {
        self.init(
            remoteIPAddress: value["remote_ip_address"]?.stringValue,
            connectedAt: ServerDate.date(value["connected_at"]),
            name: value["name"]?.stringValue,
            version: value["version"]?.stringValue
        )
    }

    /// From the message of the error: JSON text. A message that is not JSON names nothing.
    public init(message: String?) {
        guard let data = message?.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) else {
            self.init()
            return
        }
        self.init(value: HADashboardValue(any: json))
    }

    /// The address as the dialog shows it until asked (`obfuscateUrl`).
    public var maskedIPAddress: String? {
        remoteIPAddress.map(CloudObfuscation.obfuscate)
    }
}
