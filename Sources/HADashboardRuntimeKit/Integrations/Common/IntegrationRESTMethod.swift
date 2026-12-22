import Foundation

/// The method of a request to the server's REST API.
public enum IntegrationRESTMethod: String, CaseIterable, Sendable {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
}
