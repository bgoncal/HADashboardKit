import Foundation

/// A cluster of a device (`Cluster`): its name and id, the endpoint it is on, and whether it is
/// an input (`in`) or output (`out`) cluster.
public struct ZHACluster: Hashable, Sendable, Identifiable {
    public var name: String
    public var clusterId: Int
    public var endpointId: Int
    public var type: String

    public init(name: String, clusterId: Int, endpointId: Int, type: String) {
        self.name = name
        self.clusterId = clusterId
        self.endpointId = endpointId
        self.type = type
    }

    public init?(value: HADashboardValue) {
        guard let clusterId = value["id"]?.intValue, let endpointId = value["endpoint_id"]?.intValue else {
            return nil
        }
        self.init(
            name: value["name"]?.stringValue ?? "",
            clusterId: clusterId,
            endpointId: endpointId,
            type: value["type"]?.stringValue ?? ""
        )
    }

    /// What tells a cluster from the others of its device.
    public var id: String {
        "\(endpointId)-\(clusterId)-\(type)"
    }

    /// As the frontend sends it back, in a group binding.
    public var value: HADashboardValue {
        [
            "name": .string(name),
            "id": .number(Double(clusterId)),
            "endpoint_id": .number(Double(endpointId)),
            "type": .string(type),
        ]
    }

    /// The clusters of an answer, as the frontend sorts them: by name.
    public static func list(from value: HADashboardValue) -> [ZHACluster] {
        (value.arrayValue ?? []).compactMap(ZHACluster.init(value:))
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    /// The id as the frontend writes it: `0x0006`.
    public static func hex(_ number: Int, digits: Int = 4) -> String {
        let text = String(number, radix: 16)
        return "0x" + String(repeating: "0", count: max(0, digits - text.count)) + text
    }
}
