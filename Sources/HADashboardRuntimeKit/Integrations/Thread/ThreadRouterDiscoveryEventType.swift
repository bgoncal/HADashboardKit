import Foundation

/// What a message of the border routers' discovery says (`ThreadRouterDiscoveryEvent.type`).
public enum ThreadRouterDiscoveryEventType: String, CaseIterable, Sendable {
    case routerDiscovered = "router_discovered"
    case routerRemoved = "router_removed"
    /// A message this version does not know, which changes nothing.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
