import Foundation

/// Where a pipeline's run is (`PipelineRun.stage`), in the order a run goes through them.
public enum PipelineRunStage: String, CaseIterable, Sendable {
    case ready
    case wakeWord = "wake_word"
    case speechToText = "stt"
    case intent
    case textToSpeech = "tts"
    case done
    case error
    case unknown

    /// The frontend's `STAGES`.
    public var order: Int {
        switch self {
        case .ready: 0
        case .wakeWord: 1
        case .speechToText: 2
        case .intent: 3
        case .textToSpeech: 4
        case .done: 5
        case .error: 6
        case .unknown: 7
        }
    }
}
