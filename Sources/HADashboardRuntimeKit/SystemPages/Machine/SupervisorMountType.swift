import Foundation

/// What kind of storage the Supervisor mounted (`SupervisorMountType`).
public enum SupervisorMountType: String, CaseIterable, Sendable {
    case bind
    case cifs
    case disk
    case nfs
    case unknown
}
