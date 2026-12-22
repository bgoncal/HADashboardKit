import Foundation

/// An entity of the expose page: the assistants it is exposed to, and which of them the YAML
/// configuration decides.
public struct VoiceExposureRow: Identifiable, Equatable, Sendable {
    public var entityId: String
    public var assistants: [VoiceAssistant]
    public var manualAssistants: [VoiceAssistant]

    public var id: String {
        entityId
    }

    public init(entityId: String, assistants: [VoiceAssistant], manualAssistants: [VoiceAssistant] = []) {
        self.entityId = entityId
        self.assistants = assistants
        self.manualAssistants = manualAssistants
    }
}
