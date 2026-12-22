import Foundation

/// What the registry keeps of an entity that matters to voice assistants
/// (`ExtEntityRegistryEntry`, from `config/entity_registry/get_entries`): its aliases.
public struct VoiceEntityEntry: Identifiable, Equatable, Sendable {
    public var entityId: String
    /// The other names assistants know the entity by, in order; `nil` among them stands for the
    /// entity's own name.
    public var aliases: [String?]

    public var id: String {
        entityId
    }

    public init(entityId: String, aliases: [String?] = []) {
        self.entityId = entityId
        self.aliases = aliases
    }

    public init?(value: HADashboardValue) {
        guard let entityId = value["entity_id"]?.stringValue else {
            return nil
        }
        // A `null` alias is read from the array itself: the accessors treat it as missing.
        let aliases = (value.objectValue?["aliases"]?.arrayValue ?? []).map { $0.isNull ? nil : $0.stringValue }
        self.init(entityId: entityId, aliases: aliases)
    }

    /// The entries of a `config/entity_registry/get_entries` answer, by entity id; the entities
    /// the registry does not know (answered `null`) are left out.
    public static func entries(from value: HADashboardValue) -> [String: VoiceEntityEntry] {
        (value.objectValue ?? [:]).compactMapValues(VoiceEntityEntry.init(value:))
    }

    /// The aliases that are written out, without the entity's own name.
    public var writtenAliases: [String] {
        aliases.compactMap { $0 }
    }

    /// Whether the entity's own name is among its aliases.
    public var usesNameAsAlias: Bool {
        aliases.contains { $0 == nil }
    }

    /// The aliases with the entity's own name switched on or off (`_toggleEntityNameAlias`): it
    /// goes first.
    public func aliases(usingName: Bool) -> [String?] {
        usingName ? [nil] + writtenAliases.map(Optional.some) : writtenAliases.map(Optional.some)
    }

    /// The aliases with the written ones replaced (`_aliasesChanged`), the entity's own name kept
    /// where it was switched on.
    public func aliases(written: [String]) -> [String?] {
        (usesNameAsAlias ? [nil] : []) + written.map(Optional.some)
    }

    /// The aliases as they are saved (`_saveAliases`): trimmed, the empty ones dropped, the
    /// entity's own name first.
    public static func saved(_ aliases: [String?]) -> [String?] {
        let written = aliases.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        return (aliases.contains { $0 == nil } ? [nil] : []) + written.map(Optional.some)
    }
}
