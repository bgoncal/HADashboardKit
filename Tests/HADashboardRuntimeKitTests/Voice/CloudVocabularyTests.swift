import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The fixed vocabularies of Home Assistant Cloud's pages, as the server and the frontend spell
/// them, and what the sign-in form does with what the server refuses.
struct CloudVocabularyTests {
    @Test func rawValues() {
        #expect(CloudEventType.allCases.map(\.rawValue) == [
            "login", "logout", "auto_login_cancelled", "auto_login_failed", "unknown",
        ])
        #expect(CloudLoginErrorCode.allCases.map(\.rawValue) == [
            "mfarequired", "alreadyconnectederror", "PasswordChangeRequired", "usernotfound", "UserNotConfirmed",
            "mfaexpiredornotstarted", "invalidtotpcode", "unknown",
        ])
        #expect(CloudStartFeature.allCases.map(\.rawValue) == [
            "feature_support", "feature_remote", "feature_backup", "feature_voice_control", "feature_voice_quality",
            "feature_companion",
        ])
        #expect(CloudStatusDot.allCases.map(\.rawValue) == ["enabled", "warning", "disabled"])
        #expect(CloudSubscriptionStatus.allCases.map(\.rawValue) == ["active", "canceled", "expired", "trialing", "unknown"])
        #expect(CloudAccountState.allCases.map(\.rawValue) == ["subscribed", "trial", "canceled", "expired", "unknown"])
        #expect(CloudFeatureStatus.allCases.map(\.rawValue) == ["on", "off", "inactive", "preparing", "error"])
    }

    @Test func anEventOrACodeThatIsNotKnownIsUnknown() {
        #expect(CloudEventType(event: ["type": "logout"]) == .logout)
        #expect(CloudEventType(event: ["type": "made_up"]) == .unknown)
        #expect(CloudLoginErrorCode(code: "mfarequired") == .mfaRequired)
        #expect(CloudLoginErrorCode(code: "made_up") == .unknown)
        #expect(CloudLoginErrorCode(code: nil) == .unknown)
    }

    @Test func theSignInFormActsOnTheServersCode() {
        #expect(CloudLoginFailure(error: VoiceServerError(code: "mfarequired"), email: "a@b.c") == .askCode)
        #expect(CloudLoginFailure(error: VoiceServerError(code: "PasswordChangeRequired"), email: "a@b.c")
            == .passwordChangeRequired)
        // An address typed with capitals that is not known is tried again in lower case.
        #expect(CloudLoginFailure(error: VoiceServerError(code: "usernotfound"), email: "A@b.c") == .retryLowercased)
        #expect(CloudLoginFailure(error: VoiceServerError(code: "usernotfound", message: "No user"), email: "a@b.c")
            == .message("No user"))
        #expect(CloudLoginFailure(error: VoiceServerError(code: "invalidtotpcode"), email: "a@b.c")
            == .code(.invalidTotpCode))
        #expect(CloudLoginFailure(error: VoiceServerError(message: ""), email: "a@b.c") == .message(nil))
    }

    @Test func aFeatureIsOnOffOrWaitingForASubscription() {
        #expect(CloudFeatureStatus(isEnabled: true, hasActiveSubscription: true) == .on)
        #expect(CloudFeatureStatus(isEnabled: true, hasActiveSubscription: false) == .inactive)
        #expect(CloudFeatureStatus(isEnabled: false, hasActiveSubscription: true) == .off)
        #expect(CloudAccountState(status: .trialing, isActive: true) == .trial)
        #expect(CloudAccountState(status: .active, isActive: false) == .expired)
        #expect(CloudAccountState(status: nil, isActive: true) == .subscribed)
    }
}
