import Foundation

/// The state a node is in (`NodeStatus`).
public enum ZWaveJSNodeStatus: Int, CaseIterable, Sendable {
    case unknown = 0
    case asleep = 1
    case awake = 2
    case dead = 3
    case alive = 4

    /// The case a number the server sent stands for; ``unknown`` for one that stands for none.
    public init(number: Int?) {
        self = number.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The case a value the server sent stands for.
    public init(value: HADashboardValue?) {
        self.init(number: value?.intValue)
    }
}
