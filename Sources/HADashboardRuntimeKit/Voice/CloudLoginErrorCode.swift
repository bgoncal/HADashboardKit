import Foundation

/// Why `/api/cloud/login` refused, by the `code` of its answer, as the frontend's sign-in form
/// tells them apart (`cloud-login._handleCloudLoginError`).
public enum CloudLoginErrorCode: String, CaseIterable, Sendable {
    /// The account asks for the code of a second factor.
    case mfaRequired = "mfarequired"
    /// Another Home Assistant is signed in to the account; the message holds which, as JSON.
    case alreadyConnected = "alreadyconnectederror"
    case passwordChangeRequired = "PasswordChangeRequired"
    case userNotFound = "usernotfound"
    case userNotConfirmed = "UserNotConfirmed"
    case mfaExpiredOrNotStarted = "mfaexpiredornotstarted"
    case invalidTotpCode = "invalidtotpcode"
    case unknown

    public init(code: String?) {
        self = code.flatMap(CloudLoginErrorCode.init(rawValue:)) ?? .unknown
    }
}
