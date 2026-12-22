import Foundation

/// How the adapter's communication went (`ZWaveJSControllerStatisticsUpdatedMessage`), with the
/// frontend's order of the figures.
public struct ZWaveJSControllerStatistics: Equatable, Sendable {
    /// A figure of the statistics, in the order the page lists them.
    public enum Figure: String, CaseIterable, Sendable {
        case messagesTX = "messages_tx"
        case messagesRX = "messages_rx"
        case messagesDroppedTX = "messages_dropped_tx"
        case messagesDroppedRX = "messages_dropped_rx"
        case nak
        case can
        case timeoutACK = "timeout_ack"
        case timeoutResponse = "timeout_response"
        case timeoutCallback = "timeout_callback"
    }

    public var figures: [Figure: Int]

    public init(figures: [Figure: Int] = [:]) {
        self.figures = figures
    }

    public init(value: HADashboardValue) {
        var figures: [Figure: Int] = [:]
        for figure in Figure.allCases {
            figures[figure] = value[figure.rawValue]?.intValue
        }
        self.init(figures: figures)
    }

    public subscript(figure: Figure) -> Int? {
        figures[figure]
    }
}
