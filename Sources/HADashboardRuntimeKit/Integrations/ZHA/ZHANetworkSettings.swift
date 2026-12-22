import Foundation

/// The Zigbee network as its settings tell it (`ZHANetworkSettings`): the channel, the ids, the
/// coordinator, and the adapter it runs on.
public struct ZHANetworkSettings: Equatable, Sendable {
    public var channel: Int?
    public var panId: String?
    public var extendedPanId: String?
    public var coordinatorIEEE: String?
    public var radioType: String?
    /// Where the adapter is: a serial port or a socket.
    public var devicePath: String?
    public var baudrate: Int?

    /// The address of the Silicon Labs multiprotocol app, whose channel is not Zigbee's alone to
    /// change (`MULTIPROTOCOL_ADDON_URL`).
    public static let multiprotocolPath = "socket://core-silabs-multiprotocol:9999"

    /// The channels a network can be moved to (`VALID_CHANNELS` without `auto`).
    public static let channels = Array(11 ... 26)

    public init(
        channel: Int? = nil,
        panId: String? = nil,
        extendedPanId: String? = nil,
        coordinatorIEEE: String? = nil,
        radioType: String? = nil,
        devicePath: String? = nil,
        baudrate: Int? = nil
    ) {
        self.channel = channel
        self.panId = panId
        self.extendedPanId = extendedPanId
        self.coordinatorIEEE = coordinatorIEEE
        self.radioType = radioType
        self.devicePath = devicePath
        self.baudrate = baudrate
    }

    public init(value: HADashboardValue) {
        let network = value["settings"]?["network_info"]
        self.init(
            channel: network?["channel"]?.intValue,
            panId: network?["pan_id"]?.stringValue,
            extendedPanId: network?["extended_pan_id"]?.stringValue,
            coordinatorIEEE: value["settings"]?["node_info"]?["ieee"]?.stringValue,
            radioType: value["radio_type"]?.stringValue,
            devicePath: value["device"]?["path"]?.stringValue,
            baudrate: value["device"]?["baudrate"]?.intValue
        )
    }

    /// Whether the adapter is shared with Thread through the multiprotocol app, in which case the
    /// channel is changed from the hardware's own settings.
    public var isMultiprotocol: Bool {
        devicePath == Self.multiprotocolPath
    }

    /// Whether the baudrate is shown: there is one, and the adapter is not behind a socket.
    public var showsBaudrate: Bool {
        (baudrate ?? 0) != 0 && devicePath?.hasPrefix("socket://") != true
    }
}
