import Foundation

/// A tab of an app's page, by its segment of the address (`supervisor-app-router.ts`).
public enum AppTab: String, CaseIterable, Sendable {
    case info
    case documentation
    case configuration = "config"
    case logs
    case unknown
}
