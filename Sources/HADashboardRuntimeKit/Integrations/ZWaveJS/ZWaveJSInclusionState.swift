import Foundation

/// What the controller is doing about inclusion (`InclusionState`).
public enum ZWaveJSInclusionState: Int, CaseIterable, Sendable {
    /// The controller isn't doing anything regarding inclusion.
    case idle = 0
    /// Waiting for a node to be included.
    case including = 1
    /// Waiting for a node to be excluded.
    case excluding = 2
    /// Busy including or excluding a node.
    case busy = 3
    /// Listening for SmartStart nodes to announce themselves.
    case smartStart = 4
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

    /// Whether a device can be added or removed now: the controller is idle, or only listening
    /// for SmartStart devices.
    public var allowsInclusion: Bool {
        self == .idle || self == .smartStart
    }
}
