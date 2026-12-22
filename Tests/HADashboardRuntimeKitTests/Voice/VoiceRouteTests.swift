import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The frontend's addresses of the voice assistants' and Cloud's pages, read and written back.
struct VoiceRouteTests {
    @Test func theAssistantsPageHasTwoAddresses() {
        #expect(VoiceRoute(address: "/config/voice-assistants") == .assistants)
        #expect(VoiceRoute(address: "/config/voice-assistants/") == .assistants)
        #expect(VoiceRoute(address: "/config/voice-assistants/assistants") == .assistants)
        #expect(VoiceRoute.assistants.address == "/config/voice-assistants/assistants")
    }

    @Test func theExposePageReadsItsAssistants() {
        #expect(VoiceRoute(address: "/config/voice-assistants/expose") == .expose(assistants: []))
        #expect(VoiceRoute(address: "/config/voice-assistants/expose?assistants=conversation&historyBack")
            == .expose(assistants: ["conversation"]))
        #expect(VoiceRoute(address: "/config/voice-assistants/expose?assistants=cloud.alexa,cloud.google_assistant")
            == .expose(assistants: ["cloud.alexa", "cloud.google_assistant"]))
        #expect(VoiceRoute.expose(assistants: ["conversation"]).address
            == "/config/voice-assistants/expose?assistants=conversation")
        #expect(VoiceRoute.expose(assistants: []).address == "/config/voice-assistants/expose")
    }

    @Test func debuggingIsByPipelineOrARunToStart() {
        #expect(VoiceRoute(address: "/config/voice-assistants/debug/01abc") == .debug(pipelineId: "01abc"))
        #expect(VoiceRoute(address: "/config/voice-assistants/debug") == .debugRun(pipelineId: nil))
        #expect(VoiceRoute(address: "/config/voice-assistants/debug?pipeline=01abc") == .debugRun(pipelineId: "01abc"))
        #expect(VoiceRoute.debug(pipelineId: "01abc").address == "/config/voice-assistants/debug/01abc")
        #expect(VoiceRoute.debugRun(pipelineId: "01abc").address == "/config/voice-assistants/debug?pipeline=01abc")
        #expect(VoiceRoute.debugRun(pipelineId: nil).address == "/config/voice-assistants/debug")
    }

    @Test func assistDevicesAndUnknownPages() {
        #expect(VoiceRoute(address: "/config/voice-assistants/assist/devices") == .assistDevices)
        #expect(VoiceRoute.assistDevices.address == "/config/voice-assistants/assist/devices")
        // The frontend's router shows its default page for a page it does not know.
        #expect(VoiceRoute(address: "/config/voice-assistants/made-up") == .assistants)
    }

    @Test func cloudPagesAreReadByName() {
        #expect(VoiceRoute(address: "/config/cloud") == .cloud(.start))
        #expect(VoiceRoute(address: "/config/cloud/login") == .cloud(.login))
        #expect(VoiceRoute(address: "/config/cloud/forgot-password") == .cloud(.forgotPassword))
        #expect(VoiceRoute(address: "/config/cloud/voice-assistants") == .cloud(.voiceAssistants))
        #expect(VoiceRoute(address: "/config/cloud/made-up") == .cloud(.unknown))
        #expect(VoiceRoute.cloud(.account).address == "/config/cloud/account")
        #expect(VoiceRoute.cloud(.unknown).address == "/config/cloud")
    }

    @Test func otherAddressesAreNotThisSlices() {
        #expect(VoiceRoute(address: "/config/voice-assistant") == nil)
        #expect(VoiceRoute(address: "/config/cloudy") == nil)
        #expect(VoiceRoute(address: "/config/entities") == nil)
    }

    @Test func cloudHasNoPageYet() {
        #expect(VoiceRoute.assistants.hasPage)
        #expect(VoiceRoute.expose(assistants: []).hasPage)
        #expect(VoiceRoute.debug(pipelineId: "a").hasPage)
        #expect(VoiceRoute.debugRun(pipelineId: nil).hasPage)
        #expect(VoiceRoute.assistDevices.hasPage)
        #expect(!VoiceRoute.cloud(.account).hasPage)
    }

    @Test func cloudPagesAreGuardedBySignIn() {
        #expect(CloudPage.account.guarded(isLoggedIn: false) == .start)
        #expect(CloudPage.login.guarded(isLoggedIn: true) == .account)
        #expect(CloudPage.remote.guarded(isLoggedIn: true) == .remote)
        #expect(CloudPage.login.guarded(isLoggedIn: false) == .login)
        #expect(CloudPage.unknown.guarded(isLoggedIn: false) == .start)
        #expect(CloudPage.login.guarded(isLoggedIn: false, isWaitingForAutoLogin: true) == .register)
        #expect(CloudPage.register.guarded(isLoggedIn: false, isWaitingForAutoLogin: true) == .register)
    }
}
