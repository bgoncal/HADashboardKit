import Foundation

/// Why the server refused a request of the system's pages: its error's code, which some pages
/// act on as the frontend does (`password_incorrect`, `decrypt_not_supported`, `not_found`,
/// `unknown_command` on a server without the integration), and its words, when it said any.
public struct SystemPagesServerError: Error, Equatable, Sendable {
    /// The `code` of the WebSocket error, or of a REST failure the HTTP status as text (`"404"`).
    public var code: String?
    public var message: String?

    public init(code: String? = nil, message: String? = nil) {
        self.code = code
        self.message = message
    }
}
