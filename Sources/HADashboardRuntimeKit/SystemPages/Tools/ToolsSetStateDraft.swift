import Foundation

/// The state being set for an entity in the states tool (`tools-state-sidebar`'s Set state): the
/// state as text and the attributes as YAML, loaded from what the entity is now. Setting it only
/// changes what Home Assistant has recorded; the device is not told.
public struct ToolsSetStateDraft: Equatable, Sendable {
    public var entityId: String
    public var state: String
    /// The attributes as they are being written, in YAML.
    public var attributesYAML: String

    public init(entityId: String, state: String, attributesYAML: String) {
        self.entityId = entityId
        self.state = state
        self.attributesYAML = attributesYAML
    }

    /// The attributes read from the YAML: a mapping, or none when nothing is written. `nil` when
    /// the YAML cannot be read or is not a mapping, which the frontend's editor calls invalid.
    public var attributes: HADashboardValue? {
        guard !attributesYAML.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return [:]
        }
        guard let value = try? HADashboardValue(yaml: attributesYAML) else {
            return nil
        }
        if value.isNull {
            return [:]
        }
        return value.objectValue == nil ? nil : value
    }

    /// Whether the state can be set: the YAML reads (the frontend's `_validYaml`).
    public var isValid: Bool {
        attributes != nil
    }

    /// The request that sets it; `nil` while the YAML does not read.
    public var request: SystemPagesServerRequest? {
        attributes.map { .setState(entityId: entityId, state: state, attributes: $0) }
    }
}
