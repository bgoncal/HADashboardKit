import Foundation

/// What a mounted storage is used for (`SupervisorMountUsage`).
public enum SupervisorMountUsage: String, CaseIterable, Sendable {
    case backup
    case media
    case share
    case unknown
}
