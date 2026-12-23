import Foundation

/// Why a dashboard could not be read or saved.
public enum DashboardEditStoreError: Error, Equatable, Sendable {
    /// Nothing is stored for the dashboard: it is still generated.
    case notStored
    /// What the server said, when it said anything.
    case failed(String?)

    /// What the server said about any error a store throws.
    static func message(of error: Error) -> String? {
        switch error {
        case let DashboardEditStoreError.failed(message): message
        case DashboardEditStoreError.notStored: nil
        default: error.localizedDescription
        }
    }
}
