import Foundation

/// An entity's settings for voice assistants (`entity-voice-settings`): which assistants it is
/// exposed to, the names they know it by, and what changing either sends.
public struct RegistriesEntityVoiceSettings: Equatable, Sendable {
    public let entityId: String
    /// The assistants the server has, in the frontend's order: Assist, then Alexa and Google
    /// when Home Assistant Cloud serves them.
    public var assistants: [VoiceAssistant]
    /// The assistants the entity is exposed to.
    public var exposed: Set<VoiceAssistant>
    /// The entity's aliases, `nil` for an entity with no entry in the registry, which can have
    /// none. `nil` among them stands for the entity's own name.
    public var aliases: [String?]?

    public init(
        entityId: String,
        assistants: [VoiceAssistant] = [.assist],
        exposed: Set<VoiceAssistant> = [],
        aliases: [String?]? = nil
    ) {
        self.entityId = entityId
        self.assistants = assistants
        self.exposed = exposed
        self.aliases = aliases
    }

    /// The settings of an entity from what the server lists.
    ///
    /// The frontend offers Alexa and Google when the cloud account has them on
    /// (`cloud/status`). Without that answer, the ones that some entity is exposed to, or that
    /// the entity's entry keeps options for, are taken as on.
    public init(entityId: String, entry: RegistriesEntityEntry?, exposedEntities: ExposedEntities) {
        let known = Set(exposedEntities.assistants.values.flatMap { $0 })
            .union(VoiceAssistant.allCases.filter { entry?.options[$0.rawValue] != nil })
        self.init(
            entityId: entityId,
            assistants: [.assist] + [VoiceAssistant.alexa, .googleAssistant].filter(known.contains),
            exposed: exposedEntities.assistants[entityId] ?? [],
            aliases: entry?.aliases
        )
    }

    // MARK: - Exposing

    /// Whether the entity is exposed to any of the assistants (`anyExposed`): the header's switch.
    public var isExposed: Bool {
        assistants.contains(where: exposed.contains)
    }

    public func isExposed(to assistant: VoiceAssistant) -> Bool {
        assistants.contains(assistant) && exposed.contains(assistant)
    }

    /// Exposes the entity to every assistant at once, or takes it back from all (`_toggleAll`).
    public mutating func exposeAll(_ shouldExpose: Bool) -> RegistriesServerRequest {
        exposed = shouldExpose ? exposed.union(assistants) : exposed.subtracting(assistants)
        return .exposeEntities(
            assistants: assistants.map(\.rawValue),
            entityIds: [entityId],
            shouldExpose: shouldExpose
        )
    }

    /// Exposes the entity to one assistant, or takes it back (`_toggleAssistant`).
    public mutating func expose(to assistant: VoiceAssistant, _ shouldExpose: Bool) -> RegistriesServerRequest {
        if shouldExpose {
            exposed.insert(assistant)
        } else {
            exposed.remove(assistant)
        }
        return .exposeEntities(assistants: [assistant.rawValue], entityIds: [entityId], shouldExpose: shouldExpose)
    }

    // MARK: - Aliases

    /// Whether the entity's own name is used as its first alias.
    public var hasNameAlias: Bool {
        (aliases ?? []).contains { $0 == nil }
    }

    /// The aliases that are names of their own, in their order.
    public var names: [String] {
        (aliases ?? []).compactMap { $0 }
    }

    /// Puts the entity's own name first among its aliases, or takes it out
    /// (`_toggleEntityNameAlias`), and gives the request that saves it.
    public mutating func setNameAlias(_ isEnabled: Bool) -> RegistriesServerRequest {
        let ownName: [String?] = isEnabled ? [nil] : []
        aliases = ownName + names.map(Optional.some)
        return aliasesRequest
    }

    /// Replaces the aliases that are names, keeping the entity's own name where it is among them
    /// (`_aliasesChanged`), and gives the request that saves them.
    public mutating func setNames(_ names: [String]) -> RegistriesServerRequest {
        let ownName: [String?] = hasNameAlias ? [nil] : []
        aliases = ownName + names.map(Optional.some)
        return aliasesRequest
    }

    /// Saves the aliases (`_saveAliases`): the entity's own name first when it is used, then the
    /// names trimmed, without the empty ones.
    public var aliasesRequest: RegistriesServerRequest {
        let trimmed = names.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        let ownName: [HADashboardValue] = hasNameAlias ? [.null] : []
        return .updateEntity(
            entityId: entityId,
            changes: ["aliases": .array(ownName + trimmed.map(HADashboardValue.string))]
        )
    }

    /// What aliases are for, and how each assistant the entity is exposed to uses them.
    public func aliasesDescription(_ strings: RegistriesEntityStrings) -> String {
        let toAlexa = isExposed(to: .alexa)
        let toGoogle = isExposed(to: .googleAssistant)
        var sentences = [strings.aliasesDescription]
        if toAlexa {
            sentences.append(strings.aliasesDescriptionAlexa)
        }
        if toGoogle {
            sentences.append(strings.aliasesDescriptionGoogle)
        }
        if exposed.contains(.assist), toAlexa || toGoogle {
            sentences.append(strings.aliasesDescriptionAssist)
        }
        return sentences.joined(separator: " ")
    }
}
