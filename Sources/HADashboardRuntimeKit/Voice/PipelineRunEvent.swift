import Foundation

/// One thing a pipeline said of its run (`PipelineRunEvent`): what happened, when, and with what.
public struct PipelineRunEvent: Equatable, Sendable {
    public var type: PipelineRunEventType
    /// The type as the server wrote it, for one this version does not know.
    public var rawType: String
    public var timestamp: Date?
    public var data: HADashboardValue

    public init(type: PipelineRunEventType, timestamp: Date? = nil, data: HADashboardValue = .null) {
        self.type = type
        self.rawType = type.rawValue
        self.timestamp = timestamp
        self.data = data
    }

    public init?(value: HADashboardValue) {
        guard let rawType = value["type"]?.stringValue else {
            return nil
        }
        self.type = PipelineRunEventType(rawValue: rawType) ?? .unknown
        self.rawType = rawType
        self.timestamp = ServerDate.date(value["timestamp"])
        self.data = value["data"] ?? .null
    }

    /// The events of an `assist_pipeline/pipeline_debug/get` answer.
    public static func list(from value: HADashboardValue) -> [PipelineRunEvent] {
        (value["events"]?.arrayValue ?? []).compactMap(PipelineRunEvent.init(value:))
    }

    /// Whether the run is over with this event.
    public var endsRun: Bool {
        type == .runEnd || type == .error
    }
}
