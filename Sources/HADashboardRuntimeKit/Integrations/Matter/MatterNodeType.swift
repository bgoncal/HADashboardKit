import Foundation

/// What kind of node a Matter device is (`NodeType`).
public enum MatterNodeType: String, CaseIterable, Sendable {
    case endDevice = "end_device"
    case sleepyEndDevice = "sleepy_end_device"
    case routingEndDevice = "routing_end_device"
    case bridge
    /// What the server says when it does not know, and what any other word is read as.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
