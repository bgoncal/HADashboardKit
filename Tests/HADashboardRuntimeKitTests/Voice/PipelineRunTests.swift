import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A pipeline's run as its events tell it, the way the frontend's `processEvent` does.
struct PipelineRunTests {
    private func event(_ type: String, _ timestamp: String, _ data: HADashboardValue = .null) -> PipelineRunEvent? {
        PipelineRunEvent(value: .object(["type": .string(type), "timestamp": .string(timestamp), "data": data]))
    }

    private var events: [PipelineRunEvent] {
        [
            event("run-start", "2026-12-21T21:40:03.000000+00:00", ["pipeline": "a", "language": "en"]),
            event("stt-start", "2026-12-21T21:40:03.100000+00:00", ["engine": "stt.whisper", "metadata": ["language": "en"]]),
            event("stt-vad-end", "2026-12-21T21:40:05.000000+00:00", ["timestamp": 1900]),
            event("stt-end", "2026-12-21T21:40:05.500000+00:00", ["stt_output": ["text": "turn on the light"]]),
            event("intent-start", "2026-12-21T21:40:05.600000+00:00", ["engine": "conversation.home_assistant"]),
            event("intent-end", "2026-12-21T21:40:05.650000+00:00", ["intent_output": [
                "conversation_id": "c1",
                "response": ["response_type": "action_done", "speech": ["plain": ["speech": "Turned on the light"]]],
            ]]),
            event("run-end", "2026-12-21T21:40:05.700000+00:00"),
        ].compactMap { $0 }
    }

    @Test func aRunStartsWithItsStartAndNothingElse() {
        #expect(PipelineRun(events: []) == nil)
        #expect(PipelineRun(events: Array(events.dropFirst())) == nil)
        let run = PipelineRun(events: Array(events.prefix(1)))
        #expect(run?.stage == .ready)
        #expect(run?.run["pipeline"] == "a")
        #expect(run?.isFinished == false)
    }

    @Test func theStagesFollowTheEvents() throws {
        let run = try #require(PipelineRun(events: events))
        #expect(run.stage == .done)
        #expect(run.isFinished)
        #expect(!run.hasError)
        #expect(run.doneStages == [.speechToText, .intent])
        // A stage's start and its end are one.
        #expect(run.stages[.speechToText]?["engine"] == "stt.whisper")
        #expect(run.stages[.speechToText]?["stt_output"]?["text"] == "turn on the light")
        #expect(run.hasStage(.speechToText))
        #expect(run.hasStage(.intent))
        #expect(!run.hasStage(.textToSpeech))
        #expect(!run.hasStage(.wakeWord))
        #expect(run.lastStartedStage == .intent)
        #expect(run.conversationId == "c1")
        #expect(run.messages == [
            PipelineRunMessage(isFromUser: true, text: "turn on the light"),
            PipelineRunMessage(isFromUser: false, text: "Turned on the light"),
        ])
        #expect(run.events.count == 7)
    }

    @Test func aStageIsTimedFromItsStartOrFromTheEndOfTheVoice() throws {
        let run = try #require(PipelineRun(events: events))
        // Speech-to-text from the end of the voice, when the server said when that was.
        #expect(abs((run.duration(of: .speechToText) ?? 0) - 0.5) < 0.001)
        #expect(abs((run.duration(of: .intent) ?? 0) - 0.05) < 0.001)
        #expect(run.duration(of: .textToSpeech) == nil)
        #expect(run.hasStarted(.intent))
        #expect(!run.hasStarted(.textToSpeech))
    }

    @Test func anErrorEndsTheRunAtTheStageItWasIn() throws {
        var run = try #require(PipelineRun(events: Array(events.prefix(2))))
        #expect(run.stage == .speechToText)
        try run.process(#require(event("error", "2026-12-21T21:40:09.000000+00:00", [
            "code": "stt-no-text-recognized", "message": "No text recognized",
        ])))
        #expect(run.stage == .error)
        #expect(run.isFinished)
        #expect(run.hasError)
        #expect(run.errorCode == "stt-no-text-recognized")
        #expect(run.errorMessage == "No text recognized")
        #expect(run.lastStartedStage == .speechToText)
        #expect(run.events.last?.endsRun == true)
    }

    @Test func aRunFromTextHasTheStagesItWasAskedFor() throws {
        let options = PipelineRunOptions(text: "hello")
        let start = try #require(events.first)
        let run = try #require(PipelineRun(start: start, options: options))
        #expect(run.hasStage(.intent))
        #expect(!run.hasStage(.speechToText))
        #expect(!run.hasStage(.textToSpeech))
        #expect(run.messages == [PipelineRunMessage(isFromUser: true, text: "hello")])
    }

    @Test func pastRunsAreListedNewestFirst() {
        let runs = PipelineRunListing.list(from: ["pipeline_runs": [
            ["pipeline_run_id": "1", "timestamp": "2026-12-21T19:02:11.120000+00:00"],
            ["pipeline_run_id": "2", "timestamp": "2026-12-21T21:40:03.480000+00:00"],
        ]])
        #expect(runs.map(\.id) == ["2", "1"])
        #expect(runs.first?.timestamp != nil)
        #expect(PipelineRunListing.list(from: ["pipeline_runs": []]).isEmpty)
    }

    @Test func anEventOfAnUnknownTypeIsKeptAsItIs() {
        let unknown = event("made-up", "2026-12-21T21:40:03.000000+00:00")
        #expect(unknown?.type == .unknown)
        #expect(unknown?.rawType == "made-up")
        #expect(unknown?.endsRun == false)
    }
}
