import Foundation

/// What kind of network interface the Supervisor manages (`NetworkInterface.type`).
public enum SupervisorInterfaceType: String, CaseIterable, Sendable {
    case ethernet
    case wireless
    case vlan
    case unknown
}
