import Foundation

/// What the device database says of how a device is handled (`ZwaveJSNodeMetadata`): each a text
/// of instructions, in Markdown.
public struct ZWaveJSNodeMetadata: Equatable, Sendable {
    public var nodeId: Int?
    public var exclusion: String?
    public var inclusion: String?
    public var manual: String?
    public var wakeup: String?
    public var reset: String?
    public var deviceDatabaseURL: String?

    public init(
        nodeId: Int? = nil,
        exclusion: String? = nil,
        inclusion: String? = nil,
        manual: String? = nil,
        wakeup: String? = nil,
        reset: String? = nil,
        deviceDatabaseURL: String? = nil
    ) {
        self.nodeId = nodeId
        self.exclusion = exclusion
        self.inclusion = inclusion
        self.manual = manual
        self.wakeup = wakeup
        self.reset = reset
        self.deviceDatabaseURL = deviceDatabaseURL
    }

    public init(value: HADashboardValue) {
        self.init(
            nodeId: value["node_id"]?.intValue,
            exclusion: value["exclusion"]?.stringValue,
            inclusion: value["inclusion"]?.stringValue,
            manual: value["manual"]?.stringValue,
            wakeup: value["wakeup"]?.stringValue,
            reset: value["reset"]?.stringValue,
            deviceDatabaseURL: value["device_database_url"]?.stringValue
        )
    }
}
