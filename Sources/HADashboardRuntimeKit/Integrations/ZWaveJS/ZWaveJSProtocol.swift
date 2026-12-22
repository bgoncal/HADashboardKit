import Foundation

/// The protocol a device is included with (`Protocols`).
public enum ZWaveJSProtocol: Int, CaseIterable, Sendable {
    case zwave = 0
    case zwaveLongRange = 1
    /// A value this version does not know.
    case unknown = -1

    /// The case a number the server sent stands for; ``unknown`` for one that stands for none.
    public init(number: Int?) {
        self = number.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The case a value the server sent stands for.
    public init(value: HADashboardValue?) {
        self.init(number: value?.intValue)
    }
}
