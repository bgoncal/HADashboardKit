import Foundation

/// How an interface gets its addresses for one IP version (`IpConfiguration.method`).
public enum SupervisorIPMethod: String, CaseIterable, Sendable {
    case auto
    case `static`
    case disabled
    case unknown
}
