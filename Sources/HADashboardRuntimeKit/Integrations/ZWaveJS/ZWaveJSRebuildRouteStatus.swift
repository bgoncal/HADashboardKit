import Foundation

/// How far the rebuilding of one node's routes is (`rebuild_routes_status`).
public enum ZWaveJSRebuildRouteStatus: String, CaseIterable, Sendable {
    case pending
    case skipped
    case done
    case failed
    /// A value this version does not know.
    case unknown

    /// The case a name the server sent stands for; ``unknown`` for one that stands for none.
    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
