import Foundation

/// Which attribute of a device is read or written (`ReadAttributeServiceData`): the device, the
/// cluster on one of its endpoints, the attribute, and the manufacturer code to ask with when the
/// user overrides it.
public struct ZHAAttributeAddress: Equatable, Sendable {
    public var ieee: String
    public var endpointId: Int
    public var clusterId: Int
    public var clusterType: String
    public var attribute: Int
    public var manufacturer: Int?

    public init(
        ieee: String,
        endpointId: Int,
        clusterId: Int,
        clusterType: String,
        attribute: Int,
        manufacturer: Int? = nil
    ) {
        self.ieee = ieee
        self.endpointId = endpointId
        self.clusterId = clusterId
        self.clusterType = clusterType
        self.attribute = attribute
        self.manufacturer = manufacturer
    }

    /// The fields as the frontend sends them: `manufacturer` only when it is overridden.
    public var fields: [String: HADashboardValue] {
        var fields: [String: HADashboardValue] = [
            "ieee": .string(ieee),
            "endpoint_id": .number(Double(endpointId)),
            "cluster_id": .number(Double(clusterId)),
            "cluster_type": .string(clusterType),
            "attribute": .number(Double(attribute)),
        ]
        if let manufacturer {
            fields["manufacturer"] = .number(Double(manufacturer))
        }
        return fields
    }

    /// The manufacturer code a text field holds, as the frontend reads it: `parseInt(text, 10)`
    /// when there is any text, a number or nothing.
    public static func manufacturerCode(from text: String) -> Int? {
        let digits = text.trimmingCharacters(in: .whitespaces).prefix { $0.isNumber || $0 == "-" }
        return Int(digits)
    }
}
