import Foundation

/// How a request of the voice assistants' and Cloud's pages is sent over the server's REST API.
public enum VoiceHTTPMethod: String, CaseIterable, Sendable {
    case get = "GET"
    case post = "POST"
}
