import Foundation

/// What the sign-in form does once `/api/cloud/login` refused (`cloud-login._handleCloudLoginError`).
public enum CloudLoginFailure: Equatable, Sendable {
    /// Ask for the code of the second factor, and sign in again with it.
    case askCode
    /// Another Home Assistant is signed in: say which, and sign in here if the user says so,
    /// without checking the connection this time.
    case askToLogInHere(CloudOtherInstance)
    /// Say the password has to be changed, and lead to the page that resets it.
    case passwordChangeRequired
    /// The address was typed with capitals and is not known that way: sign in again in lower case.
    case retryLowercased
    /// Say why, in the frontend's words for the code.
    case code(CloudLoginErrorCode)
    /// Say why, in the server's words, or that it is not known why.
    case message(String?)

    /// - Parameters:
    ///   - error: what the server answered.
    ///   - email: the address the form sent.
    public init(error: VoiceServerError, email: String) {
        let code = CloudLoginErrorCode(code: error.code)
        switch code {
        case .mfaRequired:
            self = .askCode
        case .alreadyConnected:
            self = .askToLogInHere(CloudOtherInstance(message: error.message))
        case .passwordChangeRequired:
            self = .passwordChangeRequired
        case .userNotFound where email != email.lowercased():
            self = .retryLowercased
        case .userNotConfirmed, .mfaExpiredOrNotStarted, .invalidTotpCode:
            self = .code(code)
        case .userNotFound, .unknown:
            self = .message(error.message.flatMap { $0.isEmpty ? nil : $0 })
        }
    }
}
