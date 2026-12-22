import Foundation

/// How an interface is configured for one IP version (`IpConfiguration`).
public struct SupervisorIPConfiguration: Equatable, Sendable {
    public var method: SupervisorIPMethod
    /// `address/prefix`.
    public var addresses: [String]
    public var gateway: String?
    public var nameservers: [String]

    public init(
        method: SupervisorIPMethod = .auto,
        addresses: [String] = [],
        gateway: String? = nil,
        nameservers: [String] = []
    ) {
        self.method = method
        self.addresses = addresses
        self.gateway = gateway
        self.nameservers = nameservers
    }

    /// The configuration of an interface's `ipv4` or `ipv6`; `nil` when it has none.
    public init?(value: HADashboardValue?) {
        guard let value, value.objectValue != nil else {
            return nil
        }
        self.init(
            method: value.machineWord("method", unknown: SupervisorIPMethod.unknown) ?? .auto,
            addresses: value["address"]?.stringArrayValue ?? [],
            gateway: value["gateway"]?.stringValue,
            nameservers: value["nameservers"]?.stringArrayValue ?? []
        )
    }

    /// What is sent for it (`_updateNetwork`): the method and the name servers that are filled
    /// in, and for a static one its addresses and gateway.
    public var options: HADashboardValue {
        var options: [String: HADashboardValue] = [
            "method": .string(method == .unknown ? SupervisorIPMethod.auto.rawValue : method.rawValue),
            "nameservers": HADashboardValue(nameservers.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }),
        ]
        if method == .static {
            options["address"] = HADashboardValue(
                addresses.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            )
            if let gateway {
                options["gateway"] = .string(gateway)
            }
        }
        return .object(options)
    }
}
