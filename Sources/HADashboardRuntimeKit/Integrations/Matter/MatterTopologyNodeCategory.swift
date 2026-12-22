import Foundation

/// What a node of the Matter network is drawn as (`getTopologyNodeCategory`).
public enum MatterTopologyNodeCategory: String, CaseIterable, Sendable {
    case borderRouter = "border_router"
    case router
    case endDevice = "end_device"
    case wifiAccessPoint = "wifi_ap"
    case offline
    case unknown
    case bridge
}
