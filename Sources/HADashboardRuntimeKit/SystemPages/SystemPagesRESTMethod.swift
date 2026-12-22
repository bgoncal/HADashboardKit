import Foundation

/// How a request of the system's pages is sent over the server's REST API.
public enum SystemPagesRESTMethod: String, CaseIterable, Sendable {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
}
