import Foundation

/// Why the server refused a request of the voice assistants' or Cloud's pages: its code
/// (`not_supported`, or what `/api/cloud/*` answers in `code`) and its words, when it gave any.
public struct VoiceServerError: Error, Equatable, Sendable {
    public var code: String?
    public var message: String?

    public init(code: String? = nil, message: String? = nil) {
        self.code = code
        self.message = message
    }

    /// An assistant that cannot take an entity answers this when asked about it.
    public var isNotSupported: Bool {
        code == "not_supported"
    }
}
