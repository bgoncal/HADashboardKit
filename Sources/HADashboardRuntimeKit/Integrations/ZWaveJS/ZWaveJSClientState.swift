import Foundation

/// Whether the integration is connected to the Z-Wave JS server (`ZWaveJSClient.state`).
public enum ZWaveJSClientState: String, CaseIterable, Sendable {
    case connected
    case disconnected
    /// A value this version does not know.
    case unknown

    /// The case a name the server sent stands for; ``unknown`` for one that stands for none.
    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
