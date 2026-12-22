import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The fixed vocabularies of the voice assistants' and Cloud's pages, as the server and the
/// frontend spell them.
struct VoiceVocabularyTests {
    @Test func cloudPages() {
        #expect(CloudPage.allCases.map(\.rawValue) == [
            "start", "login", "register", "forgot-password", "account", "remote", "backup", "voice-assistants",
            "companion", "webrtc", "webhooks", "unknown",
        ])
        #expect(CloudPage.allCases.filter(\.requiresLogin).map(\.rawValue) == [
            "account", "remote", "backup", "voice-assistants", "companion", "webrtc", "webhooks",
        ])
    }

    @Test func pipelineRunEventsAndStages() {
        #expect(PipelineRunEventType.allCases.map(\.rawValue) == [
            "run-start", "run-end", "error", "wake_word-start", "wake_word-end", "stt-start", "stt-vad-start",
            "stt-vad-end", "stt-end", "intent-start", "intent-progress", "intent-end", "tts-start", "tts-end", "unknown",
        ])
        #expect(PipelineRunStage.allCases.map(\.rawValue) == [
            "ready", "wake_word", "stt", "intent", "tts", "done", "error", "unknown",
        ])
        #expect(PipelineRunStage.allCases.map(\.order) == [0, 1, 2, 3, 4, 5, 6, 7])
    }

    @Test func cloudStates() {
        #expect(CloudOnboardingItem.allCases.map(\.rawValue) == ["remote", "backup", "voice", "streaming", "unknown"])
        #expect(CloudConnectionState.allCases.map(\.rawValue) == ["disconnected", "connecting", "connected", "unknown"])
        #expect(CloudCertificateStatus.allCases.map(\.rawValue) == [
            "error", "generating", "loading", "loaded", "ready", "unknown",
        ])
        #expect(VoiceHTTPMethod.allCases.map(\.rawValue) == ["GET", "POST"])
    }
}
