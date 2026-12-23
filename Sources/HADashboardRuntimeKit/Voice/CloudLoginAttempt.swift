import Foundation

/// One go at signing in to Home Assistant Cloud (`cloud-login._login`), kept while the form asks
/// for what the server wants next: the code of a second factor goes with the same address, and with
/// the same answer to whether another Home Assistant may be signed out for it.
public struct CloudLoginAttempt: Equatable, Sendable {
    public private(set) var email: String
    /// Whether the server refuses when another Home Assistant is signed in to the account.
    public private(set) var checksConnection: Bool

    /// - Parameter email: the address as typed.
    public init(email: String, checksConnection: Bool = true) {
        self.email = CloudEmailAddress.trimmed(email)
        self.checksConnection = checksConnection
    }

    /// The same with the address in lower case.
    public var lowercased: CloudLoginAttempt {
        CloudLoginAttempt(email: email.lowercased(), checksConnection: checksConnection)
    }

    /// The same once the user said to sign in here, whoever else is signed in.
    public var loggingInHere: CloudLoginAttempt {
        CloudLoginAttempt(email: email, checksConnection: false)
    }

    public func request(password: String) -> VoiceServerRequest {
        .cloudLogin(email: email, password: password, checksConnection: checksConnection)
    }

    public func request(code: String) -> VoiceServerRequest {
        .cloudLoginCode(email: email, code: code, checksConnection: checksConnection)
    }
}
