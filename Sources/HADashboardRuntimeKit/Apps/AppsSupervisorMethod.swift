import Foundation

/// How a request is put to the Supervisor's API, as the frontend writes it in the `method` of a
/// `supervisor/api` message.
public enum AppsSupervisorMethod: String, CaseIterable, Sendable {
    case get
    case post
    case delete
}
