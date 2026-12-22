import Foundation

/// The protocol and data rate of a route (`ProtocolDataRate`).
public enum ZWaveJSProtocolDataRate: Int, CaseIterable, Sendable {
    case zwave9k6 = 1
    case zwave40k = 2
    case zwave100k = 3
    case longRange100k = 4
    /// A value this version does not know.
    case unknown = 0

    /// The case a number the server sent stands for; ``unknown`` for one that stands for none.
    public init(number: Int?) {
        self = number.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The case a value the server sent stands for.
    public init(value: HADashboardValue?) {
        self.init(number: value?.intValue)
    }
}
