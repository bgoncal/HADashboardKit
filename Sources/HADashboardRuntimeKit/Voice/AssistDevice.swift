import Foundation

/// A device that runs Assist (`AssistDevice`, `assist_pipeline/device/list`), and the entity that
/// says which pipeline it uses.
public struct AssistDevice: Identifiable, Equatable, Sendable {
    public var deviceId: String
    public var pipelineEntity: String?

    public var id: String {
        deviceId
    }

    public init(deviceId: String, pipelineEntity: String? = nil) {
        self.deviceId = deviceId
        self.pipelineEntity = pipelineEntity
    }

    /// The devices of an `assist_pipeline/device/list` answer.
    public static func list(from value: HADashboardValue) -> [AssistDevice] {
        (value.arrayValue ?? []).compactMap { device in
            device["device_id"]?.stringValue.map {
                AssistDevice(deviceId: $0, pipelineEntity: device["pipeline_entity"]?.stringValue)
            }
        }
    }

    /// The pipeline the device uses, from the state of its pipeline entity
    /// (`ha-config-voice-assistants-assist-devices._data`): `preferred` stands for the preferred
    /// one, any other state is a pipeline's id, or its name.
    public func pipeline(selected state: String?, in pipelines: VoiceAssistPipelines) -> (name: String?, isPreferred: Bool) {
        let isPreferred = state == "preferred"
        let pipeline = isPreferred ? pipelines.preferredId : state
        return (pipelines.pipeline(pipeline)?.name ?? pipeline, isPreferred)
    }
}
