import Foundation

/// The state a mounted storage is in (`SupervisorMountState`).
public enum SupervisorMountState: String, CaseIterable, Sendable {
    case active
    case activating
    case deactivating
    case failed
    case inactive
    case maintenance
    case reloading
    case unknown
}
