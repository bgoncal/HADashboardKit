import Foundation

/// What a pipeline is run with from text (`PipelineRunOptions` with a text input): where it starts
/// and ends, what is said to it, which pipeline, and the conversation it goes on with. A run from
/// audio streams the microphone to the server, which is the app's own Assist's to do.
public struct PipelineRunOptions: Equatable, Sendable {
    public var startStage: PipelineRunStage
    public var endStage: PipelineRunStage
    public var text: String
    public var pipelineId: String?
    public var conversationId: String?

    public init(
        startStage: PipelineRunStage = .intent,
        endStage: PipelineRunStage = .intent,
        text: String,
        pipelineId: String? = nil,
        conversationId: String? = nil
    ) {
        self.startStage = startStage
        self.endStage = endStage
        self.text = text
        self.pipelineId = pipelineId
        self.conversationId = conversationId
    }

    /// The fields `assist_pipeline/run` is sent with (`_doRunPipeline`): the pipeline and the
    /// conversation always, `null` for a conversation that starts.
    public var data: HADashboardValue {
        var fields: [String: HADashboardValue] = [
            "start_stage": .string(startStage.rawValue),
            "end_stage": .string(endStage.rawValue),
            "input": .object(["text": .string(text)]),
            "conversation_id": conversationId.map(HADashboardValue.string) ?? .null,
        ]
        fields["pipeline"] = pipelineId.map(HADashboardValue.string)
        return .object(fields)
    }
}
