import Foundation

/// A past run of a pipeline the server remembers (`AssistRunListing`).
public struct PipelineRunListing: Identifiable, Equatable, Sendable {
    public var id: String
    public var timestamp: Date?

    public init(id: String, timestamp: Date? = nil) {
        self.id = id
        self.timestamp = timestamp
    }

    /// The runs of an `assist_pipeline/pipeline_debug/list` answer, the newest first as the
    /// frontend lists them (the server's order, reversed).
    public static func list(from value: HADashboardValue) -> [PipelineRunListing] {
        (value["pipeline_runs"]?.arrayValue ?? []).compactMap { run in
            run["pipeline_run_id"]?.stringValue.map {
                PipelineRunListing(id: $0, timestamp: ServerDate.date(run["timestamp"]))
            }
        }
        .reversed()
    }
}
