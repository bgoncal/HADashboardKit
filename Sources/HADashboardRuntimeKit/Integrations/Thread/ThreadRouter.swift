import Foundation

/// A Thread border router found on the network (`ThreadRouter`).
public struct ThreadRouter: Equatable, Identifiable, Sendable {
    public var instanceName: String
    public var addresses: [String]
    public var borderAgentId: String?
    /// The integration whose brand icon stands for the router (`apple`, `google`, `homeassistant`…):
    /// kept as the server writes it.
    public var brand: String?
    public var extendedAddress: String
    public var extendedPanId: String
    public var modelName: String?
    public var networkName: String?
    public var server: String?
    public var threadVersion: String?
    public var isUnconfigured: Bool?
    public var vendorName: String?

    public var id: String {
        extendedAddress
    }

    public init(
        instanceName: String,
        extendedAddress: String,
        extendedPanId: String,
        addresses: [String] = [],
        borderAgentId: String? = nil,
        brand: String? = nil,
        modelName: String? = nil,
        networkName: String? = nil,
        server: String? = nil,
        threadVersion: String? = nil,
        isUnconfigured: Bool? = nil,
        vendorName: String? = nil
    ) {
        self.instanceName = instanceName
        self.addresses = addresses
        self.borderAgentId = borderAgentId
        self.brand = brand
        self.extendedAddress = extendedAddress
        self.extendedPanId = extendedPanId
        self.modelName = modelName
        self.networkName = networkName
        self.server = server
        self.threadVersion = threadVersion
        self.isUnconfigured = isUnconfigured
        self.vendorName = vendorName
    }

    public init(value: HADashboardValue) {
        self.init(
            instanceName: value["instance_name"]?.stringValue ?? "",
            extendedAddress: value["extended_address"]?.stringValue ?? "",
            extendedPanId: value["extended_pan_id"]?.stringValue ?? "",
            addresses: value["addresses"]?.stringArrayValue ?? [],
            borderAgentId: value["border_agent_id"]?.stringValue,
            brand: value["brand"]?.stringValue,
            modelName: value["model_name"]?.stringValue,
            networkName: value["network_name"]?.stringValue,
            server: value["server"]?.stringValue,
            threadVersion: value["thread_version"]?.stringValue,
            isUnconfigured: value["unconfigured"]?.boolValue,
            vendorName: value["vendor_name"]?.stringValue
        )
    }

    /// What the router is called in the list: its instance name, else its model, else its host
    /// without `.local.` (`instance_name || model_name || server?.replace(".local.", "") || ""`).
    public var displayName: String {
        if !instanceName.isEmpty {
            return instanceName
        }
        if let modelName, !modelName.isEmpty {
            return modelName
        }
        if let server, let range = server.range(of: ".local.") {
            return server.replacingCharacters(in: range, with: "")
        }
        return server ?? ""
    }
}
