import Foundation

/// The Assist pipelines in full, in the server's order as the frontend lists them, and which one
/// is preferred (`assist_pipeline/pipeline/list`).
public struct VoiceAssistPipelines: Equatable, Sendable {
    public var pipelines: [AssistPipeline]
    public var preferredId: String?

    public init(pipelines: [AssistPipeline] = [], preferredId: String? = nil) {
        self.pipelines = pipelines
        self.preferredId = preferredId
    }

    public init(value: HADashboardValue) {
        self.init(
            pipelines: (value["pipelines"]?.arrayValue ?? []).compactMap(AssistPipeline.init(value:)),
            preferredId: value["preferred_pipeline"]?.stringValue
        )
    }

    public func pipeline(_ id: String?) -> AssistPipeline? {
        id.flatMap { id in pipelines.first { $0.id == id } }
    }

    /// Whether a pipeline may be deleted: the frontend refuses to delete the preferred one.
    public func canDelete(_ id: String) -> Bool {
        id != preferredId
    }
}
