import Foundation

/// How a request of the automation, script and scene editors is sent over the server's REST API.
public enum AutomationsHTTPMethod: String, CaseIterable, Sendable {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
}
