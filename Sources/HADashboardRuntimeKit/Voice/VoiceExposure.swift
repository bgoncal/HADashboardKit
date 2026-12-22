import Foundation

/// Which entities the voice assistants are given, and what the expose page may change of it, by
/// the frontend's rules (`ha-config-voice-assistants-expose`): the assistants that are switched
/// on, the ones whose entities the YAML configuration decides, and what the address asks to see.
public struct VoiceExposure: Equatable, Sendable {
    public var exposed: ExposedEntities
    public var cloud: CloudStatus?
    /// The assistants entities can be exposed to (`getAvailableAssistants`).
    public var available: [VoiceAssistant]
    /// The assistants the address asks for (`?assistants=`); empty for all of them.
    public var filter: [VoiceAssistant]

    public init(
        exposed: ExposedEntities,
        cloud: CloudStatus? = nil,
        available: [VoiceAssistant],
        filter: [VoiceAssistant] = []
    ) {
        self.exposed = exposed
        self.cloud = cloud
        self.available = available
        self.filter = filter
    }

    /// The assistants of a query as the address writes them, the ones it does not know left out.
    public static func assistants(_ ids: [String]) -> [VoiceAssistant] {
        ids.compactMap(VoiceAssistant.init(rawValue:)).filter { $0 != .unknown }
    }

    private var manual: [VoiceAssistant] {
        var manual: [VoiceAssistant] = []
        if cloud?.isAlexaManual == true {
            manual.append(.alexa)
        }
        if cloud?.isGoogleManual == true {
            manual.append(.googleAssistant)
        }
        return manual
    }

    /// The assistants whose exposure the pages decide: the available ones, without those the YAML
    /// configuration manages.
    public var shownAssistants: [VoiceAssistant] {
        available.filter { !manual.contains($0) }
    }

    /// The assistants an action of the page is about (`_addEntry`, `_removeEntity`): the ones the
    /// address asks for, else every available one.
    public var actionAssistants: [VoiceAssistant] {
        filter.isEmpty ? available : filter
    }

    private func isManuallyExposed(_ entityId: String, to assistant: VoiceAssistant) -> Bool {
        guard let cloud, manual.contains(assistant) else {
            return false
        }
        return assistant == .alexa ? cloud.alexaEntities.matches(entityId) : cloud.googleEntities.matches(entityId)
    }

    /// The rows of the page (`_filteredEntities`), in the order of `entityIds`: the entities that
    /// have a state and are exposed to one of the assistants shown, or by the YAML configuration,
    /// narrowed to the assistants the address asks for.
    public func rows(entityIds: [String]) -> [VoiceExposureRow] {
        let shown = shownAssistants
        let manual = manual
        return entityIds.compactMap { entityId in
            let exposedTo = exposed.assistants[entityId] ?? []
            let byPages = shown.filter(exposedTo.contains)
            let byYAML = manual.filter { isManuallyExposed(entityId, to: $0) }
            let passesPages = !byPages.isEmpty
                && (filter.isEmpty || filter.contains { !manual.contains($0) && exposedTo.contains($0) })
            // An entity the filter leaves out of what the pages expose is still listed for what the
            // YAML configuration exposes it to, when the address asks for that assistant.
            let passesYAML = !byYAML.isEmpty && (filter.isEmpty || filter.contains(where: byYAML.contains))
            guard passesPages || passesYAML else {
                return nil
            }
            return VoiceExposureRow(entityId: entityId, assistants: byPages + byYAML, manualAssistants: byYAML)
        }
    }

    /// The entities that can still be exposed (`dialog-expose-entity._filterEntities`): the ones
    /// not yet exposed to every assistant the action is about.
    public func candidates(entityIds: [String]) -> [String] {
        let assistants = actionAssistants
        return entityIds.filter { entityId in
            let exposedTo = exposed.assistants[entityId] ?? []
            return !assistants.allSatisfy(exposedTo.contains)
        }
    }
}
