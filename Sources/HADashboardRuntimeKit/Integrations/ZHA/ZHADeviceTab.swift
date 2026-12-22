import Foundation

/// A tab of a Zigbee device's page (`ZHADevicePageTab`), as its address names it.
public enum ZHADeviceTab: String, CaseIterable, Sendable {
    case clusters
    case bindings
    case signature
    case neighbors
}
