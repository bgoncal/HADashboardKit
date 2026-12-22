import Foundation

/// A link between two nodes of the Matter network (`MatterNetworkTopologyConnection`).
public struct MatterTopologyConnection: Equatable, Sendable {
    public var source: String
    public var target: String
    /// `thread`, `wifi`, `ethernet`, or what a newer server names: kept as written.
    public var network: String
    public var strength: MatterTopologyStrength
    public var lqi: Double?
    public var rssi: Double?
    public var isViaRouteTable: Bool

    public init(
        source: String,
        target: String,
        network: String,
        strength: MatterTopologyStrength = .unknown,
        lqi: Double? = nil,
        rssi: Double? = nil,
        isViaRouteTable: Bool = false
    ) {
        self.source = source
        self.target = target
        self.network = network
        self.strength = strength
        self.lqi = lqi
        self.rssi = rssi
        self.isViaRouteTable = isViaRouteTable
    }

    public init?(value: HADashboardValue) {
        guard let source = value["source"]?.stringValue, let target = value["target"]?.stringValue else {
            return nil
        }
        let direction = value["source_to_target"] ?? value["target_to_source"]
        self.init(
            source: source,
            target: target,
            network: value["network"]?.stringValue ?? "",
            strength: MatterTopologyStrength(name: value["strength"]?.stringValue),
            lqi: direction?["lqi"]?.doubleValue,
            rssi: direction?["rssi"]?.doubleValue,
            isViaRouteTable: value["via_route_table"]?.boolValue ?? false
        )
    }
}
