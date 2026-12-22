import Foundation

/// How the communication with a node went (`ZWaveJSNodeStatisticsUpdatedMessage`).
public struct ZWaveJSNodeStatistics: Equatable, Sendable {
    public var commandsTX: Int
    public var commandsRX: Int
    public var commandsDroppedTX: Int
    public var commandsDroppedRX: Int
    public var timeoutResponse: Int
    /// The average round trip of a command, in milliseconds.
    public var rtt: Double?
    /// The average signal strength in dBm, or one of ``ZWaveJSRSSIError``'s values.
    public var rssi: Int?
    /// The last working route.
    public var lwr: ZWaveJSRouteStatistics?
    /// The next to last working route.
    public var nlwr: ZWaveJSRouteStatistics?

    public init(
        commandsTX: Int = 0,
        commandsRX: Int = 0,
        commandsDroppedTX: Int = 0,
        commandsDroppedRX: Int = 0,
        timeoutResponse: Int = 0,
        rtt: Double? = nil,
        rssi: Int? = nil,
        lwr: ZWaveJSRouteStatistics? = nil,
        nlwr: ZWaveJSRouteStatistics? = nil
    ) {
        self.commandsTX = commandsTX
        self.commandsRX = commandsRX
        self.commandsDroppedTX = commandsDroppedTX
        self.commandsDroppedRX = commandsDroppedRX
        self.timeoutResponse = timeoutResponse
        self.rtt = rtt
        self.rssi = rssi
        self.lwr = lwr
        self.nlwr = nlwr
    }

    public init(value: HADashboardValue) {
        self.init(
            commandsTX: value["commands_tx"]?.intValue ?? 0,
            commandsRX: value["commands_rx"]?.intValue ?? 0,
            commandsDroppedTX: value["commands_dropped_tx"]?.intValue ?? 0,
            commandsDroppedRX: value["commands_dropped_rx"]?.intValue ?? 0,
            timeoutResponse: value["timeout_response"]?.intValue ?? 0,
            rtt: value["rtt"]?.doubleValue,
            rssi: value["rssi"]?.intValue,
            lwr: ZWaveJSRouteStatistics(value: value["lwr"]),
            nlwr: ZWaveJSRouteStatistics(value: value["nlwr"])
        )
    }
}
