import Foundation

/// The Assist pipelines, and which one is preferred (`assist_pipeline/pipeline/list`).
public struct AssistPipelineList: Equatable, Sendable {
    /// The preferred one first, then by name, as the frontend lists them.
    public var pipelines: [AssistPipelineSummary]
    public var preferredId: String?

    public init(pipelines: [AssistPipelineSummary] = [], preferredId: String? = nil) {
        self.pipelines = pipelines
        self.preferredId = preferredId
    }

    public init(value: HADashboardValue) {
        let preferred = value["preferred_pipeline"]?.stringValue
        let pipelines = (value["pipelines"]?.arrayValue ?? []).compactMap(AssistPipelineSummary.init(value:))
        self.init(
            pipelines: pipelines.sorted { lhs, rhs in
                if (lhs.id == preferred) != (rhs.id == preferred) {
                    return lhs.id == preferred
                }
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            },
            preferredId: preferred
        )
    }
}
