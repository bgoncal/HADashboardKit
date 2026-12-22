import Foundation

/// The border routers found so far, kept from the messages of `thread/discover_routers`
/// (`DiscoveryStream`): a router that is discovered is added or replaced under its key, one that
/// is removed is dropped.
public struct ThreadRouterDiscovery: Equatable, Sendable {
    private var keys: [String] = []
    private var byKey: [String: ThreadRouter] = [:]

    public init() {}

    /// The routers, in the order they were first found.
    public var routers: [ThreadRouter] {
        keys.compactMap { byKey[$0] }
    }

    /// Takes a message in, and hands back the routers after it.
    @discardableResult
    public mutating func process(_ message: HADashboardValue) -> [ThreadRouter] {
        guard let key = message["key"]?.stringValue else {
            return routers
        }
        switch ThreadRouterDiscoveryEventType(name: message["type"]?.stringValue) {
        case .routerDiscovered:
            if byKey[key] == nil {
                keys.append(key)
            }
            byKey[key] = ThreadRouter(value: message["data"] ?? [:])
        case .routerRemoved:
            byKey[key] = nil
            keys.removeAll { $0 == key }
        case .unknown:
            break
        }
        return routers
    }
}
