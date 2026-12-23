import Foundation

/// A kind of entity: a domain, or one device class of it, written `light` or `sensor/battery`
/// (`data/entity/entity_type.ts`).
public struct DashboardEntityType: Hashable, Sendable {
    /// The device class an entity without one is filed under.
    public static let noDeviceClass = "none"

    public let domain: String
    public let deviceClass: String?

    public init(domain: String, deviceClass: String? = nil) {
        self.domain = domain
        self.deviceClass = deviceClass
    }

    /// Reads the way it is written in a configuration.
    public init(key: String) {
        let parts = key.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
        domain = parts.first ?? key
        deviceClass = parts.count > 1 ? parts[1] : nil
    }

    /// The way it is written in a configuration.
    public var key: String {
        deviceClass.map { "\(domain)/\($0)" } ?? domain
    }

    /// Whether an entity is of this kind.
    func matches(domain: String, deviceClass: String?) -> Bool {
        guard domain == self.domain else {
            return false
        }
        guard let wanted = self.deviceClass else {
            return true
        }
        let own = deviceClass.flatMap { $0.isEmpty ? nil : $0 } ?? Self.noDeviceClass
        return own == wanted
    }
}
