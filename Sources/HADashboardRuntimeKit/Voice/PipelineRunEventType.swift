import Foundation

/// What a pipeline says of its run as it goes (`PipelineRunEvent.type`).
public enum PipelineRunEventType: String, CaseIterable, Sendable {
    case runStart = "run-start"
    case runEnd = "run-end"
    case error
    case wakeWordStart = "wake_word-start"
    case wakeWordEnd = "wake_word-end"
    case speechToTextStart = "stt-start"
    case speechToTextVoiceStart = "stt-vad-start"
    case speechToTextVoiceEnd = "stt-vad-end"
    case speechToTextEnd = "stt-end"
    case intentStart = "intent-start"
    case intentProgress = "intent-progress"
    case intentEnd = "intent-end"
    case textToSpeechStart = "tts-start"
    case textToSpeechEnd = "tts-end"
    case unknown
}
