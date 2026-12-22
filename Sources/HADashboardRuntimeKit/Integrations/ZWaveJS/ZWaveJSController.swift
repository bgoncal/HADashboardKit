import Foundation

/// The controller of a Z-Wave network and its nodes (`ZWaveJSController`), as far as the pages
/// read it.
public struct ZWaveJSController: Equatable, Sendable {
    public var homeId: Int?
    public var sdkVersion: String?
    public var ownNodeId: Int?
    public var rfRegion: ZWaveJSRFRegion?
    public var firmwareVersion: String?
    public var isRebuildingRoutes: Bool
    public var inclusionState: ZWaveJSInclusionState
    public var nodes: [ZWaveJSNode]
    public var supportsLongRange: Bool

    public init(
        homeId: Int? = nil,
        sdkVersion: String? = nil,
        ownNodeId: Int? = nil,
        rfRegion: ZWaveJSRFRegion? = nil,
        firmwareVersion: String? = nil,
        isRebuildingRoutes: Bool = false,
        inclusionState: ZWaveJSInclusionState = .idle,
        nodes: [ZWaveJSNode] = [],
        supportsLongRange: Bool = false
    ) {
        self.homeId = homeId
        self.sdkVersion = sdkVersion
        self.ownNodeId = ownNodeId
        self.rfRegion = rfRegion
        self.firmwareVersion = firmwareVersion
        self.isRebuildingRoutes = isRebuildingRoutes
        self.inclusionState = inclusionState
        self.nodes = nodes
        self.supportsLongRange = supportsLongRange
    }

    public init(value: HADashboardValue?) {
        self.init(
            homeId: value?["home_id"]?.intValue,
            sdkVersion: value?["sdk_version"]?.stringValue,
            ownNodeId: value?["own_node_id"]?.intValue,
            rfRegion: value?["rf_region"]?.intValue.map { ZWaveJSRFRegion(number: $0) },
            firmwareVersion: value?["firmware_version"]?.stringValue,
            isRebuildingRoutes: value?["is_rebuilding_routes"]?.boolValue ?? false,
            inclusionState: ZWaveJSInclusionState(value: value?["inclusion_state"]),
            nodes: (value?["nodes"]?.arrayValue ?? []).compactMap(ZWaveJSNode.init(value:)),
            supportsLongRange: value?["supports_long_range"]?.boolValue ?? false
        )
    }
}
