import Foundation

/// Printed or logged, a request says what it asks for and never what it is sent with: a sign-in
/// holds a password.
extension VoiceServerRequest: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        command ?? path ?? "unknown"
    }

    public var debugDescription: String {
        description
    }
}
