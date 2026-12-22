import Foundation

/// A page of Home Assistant Cloud's settings, by the part of its address after `/config/cloud/`
/// (`ha-config-cloud`'s routes).
public enum CloudPage: String, CaseIterable, Sendable {
    /// What Cloud is, for someone not signed in.
    case start
    case login
    case register
    case forgotPassword = "forgot-password"
    /// The account, for someone signed in.
    case account
    /// Remote access.
    case remote
    /// Where Cloud keeps backups.
    case backup
    /// The voice of Cloud's text-to-speech.
    case voiceAssistants = "voice-assistants"
    /// What the companion apps get from Cloud.
    case companion
    /// The servers cameras stream through.
    case webrtc
    case webhooks
    case unknown

    /// The pages of someone signed in (`LOGGED_IN_URLS`); the others are of someone who is not.
    public var requiresLogin: Bool {
        switch self {
        case .account, .remote, .backup, .voiceAssistants, .companion, .webrtc, .webhooks: true
        case .start, .login, .register, .forgotPassword, .unknown: false
        }
    }

    /// The page shown for this one, as the frontend guards them (`beforeRender`): a page of the
    /// account leads to the start when nobody is signed in, the others to the account when someone
    /// is, and anything but signing up leads to it while an account waits to be confirmed.
    public func guarded(isLoggedIn: Bool, isWaitingForAutoLogin: Bool = false) -> CloudPage {
        if isLoggedIn {
            return requiresLogin ? self : .account
        }
        if requiresLogin || self == .unknown {
            return isWaitingForAutoLogin ? .register : .start
        }
        if self != .register, isWaitingForAutoLogin {
            return .register
        }
        return self
    }
}
