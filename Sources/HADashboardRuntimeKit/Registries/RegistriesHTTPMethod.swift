import Foundation

/// The method of a request of ``RegistriesServerRequest`` that goes over the server's REST API.
public enum RegistriesHTTPMethod: String, CaseIterable, Sendable {
    case post = "POST"
    case delete = "DELETE"
}
