import Foundation

/// Which entities each voice assistant is given (`homeassistant/expose_entity/list`).
public struct ExposedEntities: Equatable, Sendable {
    /// The assistants each entity is exposed to, by entity id.
    public var assistants: [String: Set<VoiceAssistant>]

    public init(assistants: [String: Set<VoiceAssistant>] = [:]) {
        self.assistants = assistants
    }

    public init(value: HADashboardValue) {
        var assistants: [String: Set<VoiceAssistant>] = [:]
        for (entityId, exposure) in value["exposed_entities"]?.objectValue ?? [:] {
            let exposedTo = (exposure.objectValue ?? [:]).compactMap { key, isExposed in
                isExposed.boolValue == true ? VoiceAssistant(rawValue: key) ?? .unknown : nil
            }
            if !exposedTo.isEmpty {
                assistants[entityId] = Set(exposedTo)
            }
        }
        self.init(assistants: assistants)
    }

    /// The entities exposed to an assistant, by id.
    public func entityIds(exposedTo assistant: VoiceAssistant) -> [String] {
        assistants.filter { $0.value.contains(assistant) }.keys.sorted()
    }
}
