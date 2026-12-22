import Foundation

/// A pipeline's run as its events tell it (`PipelineRun`, `processEvent`): the stage it is at, what
/// each stage started with and ended on, and the error that stopped it.
public struct PipelineRun: Equatable, Sendable {
    public var options: PipelineRunOptions?
    public var events: [PipelineRunEvent]
    public var stage: PipelineRunStage
    /// What the run started with: its pipeline, its language, its conversation.
    public var run: HADashboardValue
    public var errorCode: String?
    public var errorMessage: String?
    public var started: Date?
    public var finished: Date?
    /// What each stage that started said, its start and its end merged, by stage.
    public var stages: [PipelineRunStage: HADashboardValue]
    /// The stages that ended.
    public var doneStages: Set<PipelineRunStage>

    /// The stages a run goes through between its start and its end, with the events that start
    /// and end them.
    private static let transitions: [PipelineRunEventType: (stage: PipelineRunStage, ends: Bool)] = [
        .wakeWordStart: (.wakeWord, false), .wakeWordEnd: (.wakeWord, true),
        .speechToTextStart: (.speechToText, false), .speechToTextEnd: (.speechToText, true),
        .intentStart: (.intent, false), .intentEnd: (.intent, true),
        .textToSpeechStart: (.textToSpeech, false), .textToSpeechEnd: (.textToSpeech, true),
    ]

    /// A run from its first event; `nil` for any event but a start, as nothing comes before it.
    public init?(start event: PipelineRunEvent, options: PipelineRunOptions? = nil) {
        guard event.type == .runStart else {
            return nil
        }
        self.options = options
        self.events = [event]
        self.stage = .ready
        self.run = event.data
        self.started = event.timestamp
        self.stages = [:]
        self.doneStages = []
    }

    /// The run a list of events tells, as the debug page of past runs reads them; `nil` when they
    /// do not start with a start.
    public init?(events: [PipelineRunEvent]) {
        guard let first = events.first, var run = PipelineRun(start: first) else {
            return nil
        }
        for event in events.dropFirst() {
            run.process(event)
        }
        self = run
    }

    /// Takes the next event of the run.
    public mutating func process(_ event: PipelineRunEvent) {
        if let transition = Self.transitions[event.type] {
            if transition.ends {
                stages[transition.stage] = (stages[transition.stage] ?? [:]).merging(event.data.objectValue ?? [:])
                doneStages.insert(transition.stage)
            } else {
                stage = transition.stage
                stages[transition.stage] = event.data
            }
        } else if event.type == .runEnd {
            finished = event.timestamp
            stage = .done
        } else if event.type == .error {
            finished = event.timestamp
            stage = .error
            errorCode = event.data["code"]?.stringValue
            errorMessage = event.data["message"]?.stringValue
        }
        events.append(event)
    }

    public var isFinished: Bool {
        stage == .done || stage == .error
    }

    public var hasError: Bool {
        errorCode != nil || errorMessage != nil || stage == .error
    }

    /// Whether a stage is part of the run (`hasStage`): between where it was asked to start and
    /// end, or, for a past run, one that started.
    public func hasStage(_ stage: PipelineRunStage) -> Bool {
        guard let options else {
            return stages[stage] != nil
        }
        return options.startStage.order <= stage.order && stage.order <= options.endStage.order
    }

    /// The last stage that started (`lastRunStage`), under which an error is shown.
    public var lastStartedStage: PipelineRunStage {
        [PipelineRunStage.textToSpeech, .intent, .speechToText, .wakeWord].first { stages[$0] != nil } ?? .ready
    }

    /// How long a stage took, from its start to its end (`renderProgress`); speech-to-text from
    /// the end of the voice when the server said when that was. `nil` while it is not over.
    public func duration(of stage: PipelineRunStage) -> TimeInterval? {
        let name = stage.rawValue
        let preferredStart = stage == .speechToText ? "\(name)-vad-end" : "\(name)-start"
        let start = events.first { $0.rawType == preferredStart } ?? events.first { $0.rawType == "\(name)-start" }
        guard let started = start?.timestamp,
              let ended = events.first(where: { $0.rawType == "\(name)-end" })?.timestamp else {
            return nil
        }
        return ended.timeIntervalSince(started)
    }

    /// Whether a stage started (`renderProgress` shows nothing for one that did not).
    public func hasStarted(_ stage: PipelineRunStage) -> Bool {
        events.contains { $0.rawType == "\(stage.rawValue)-start" }
    }

    /// What was said, as far as the events tell (the frontend's fallback without a chat log): the
    /// text the run was given or heard, and what the agent answered.
    public var messages: [PipelineRunMessage] {
        var messages: [PipelineRunMessage] = []
        let said = options?.text
            ?? stages[.speechToText]?["stt_output"]?["text"]?.stringValue
            ?? stages[.intent]?["intent_input"]?.stringValue
        if let said, !said.isEmpty {
            messages.append(PipelineRunMessage(isFromUser: true, text: said))
        }
        if let answer = stages[.intent]?["intent_output"]?["response"]?["speech"]?["plain"]?["speech"]?.stringValue {
            messages.append(PipelineRunMessage(isFromUser: false, text: answer))
        }
        return messages
    }

    /// The conversation the run was part of, to go on with it.
    public var conversationId: String? {
        stages[.intent]?["intent_output"]?["conversation_id"]?.stringValue
    }

    /// Where the audio of the spoken answer is served, once there is one.
    public var textToSpeechURL: String? {
        stages[.textToSpeech]?["tts_output"]?["url"]?.stringValue
    }
}
