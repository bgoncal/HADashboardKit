import Foundation

/// How good a link of the Matter network is (`MatterTopologyStrength`).
public enum MatterTopologyStrength: String, CaseIterable, Sendable {
    case strong
    case medium
    case weak
    case none
    /// No measurement, the link presumed up; also what any other word is read as.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
