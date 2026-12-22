import Foundation

/// A command class of an endpoint of a node (`ZWaveJSEndpointCapability`).
public struct ZWaveJSEndpointCapability: Equatable, Identifiable, Sendable {
    public var id: Int
    public var name: String
    public var version: Int
    public var isSecure: Bool

    public init(id: Int, name: String, version: Int = 1, isSecure: Bool = false) {
        self.id = id
        self.name = name
        self.version = version
        self.isSecure = isSecure
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.intValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? "",
            version: value["version"]?.intValue ?? 1,
            isSecure: value["is_secure"]?.boolValue ?? false
        )
    }

    /// The command classes of each endpoint of a `zwave_js/node_capabilities` answer, by the
    /// endpoint's number (`ZWaveJSNodeCapabilities`).
    public static func byEndpoint(from value: HADashboardValue) -> [Int: [ZWaveJSEndpointCapability]] {
        var result: [Int: [ZWaveJSEndpointCapability]] = [:]
        for (endpoint, capabilities) in value.objectValue ?? [:] {
            guard let number = Int(endpoint) else {
                continue
            }
            result[number] = (capabilities.arrayValue ?? []).compactMap(ZWaveJSEndpointCapability.init(value:))
        }
        return result
    }
}
