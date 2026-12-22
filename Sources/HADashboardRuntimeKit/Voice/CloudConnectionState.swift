import Foundation

/// Whether the server is connected to Home Assistant Cloud (`CloudStatus.cloud`).
public enum CloudConnectionState: String, CaseIterable, Sendable {
    case disconnected
    case connecting
    case connected
    case unknown
}
