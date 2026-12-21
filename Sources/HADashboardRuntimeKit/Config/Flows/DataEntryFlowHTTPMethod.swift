import Foundation

/// How a request of a data entry flow is sent over the server's REST API.
public enum DataEntryFlowHTTPMethod: String, CaseIterable, Sendable {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
}
