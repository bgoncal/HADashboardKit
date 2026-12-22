import Foundation

/// A scene's configuration (`SceneConfig` of `src/data/scene.ts`): its name, icon, the states its
/// entities are put in, and which of them were added on their own rather than with their device.
/// What the editor does not know is kept as written.
public struct SceneConfig: Equatable, Sendable {
    public var fields: [String: HADashboardValue]

    public init(_ value: HADashboardValue = ["name": "", "entities": .object([:])]) {
        self.fields = value.objectValue ?? [:]
    }

    public var value: HADashboardValue {
        .object(fields)
    }

    /// What a copy of the scene starts with (`_duplicate` of `ha-scene-editor`): everything but its
    /// id, under its name followed by the word for a duplicate, "Movie night (Duplicate)".
    public func duplicate(suffix: String) -> HADashboardValue {
        var copy = fields
        copy["id"] = nil
        copy["name"] = .string("\(name) (\(suffix))")
        return .object(copy)
    }

    public var id: String? {
        fields["id"]?.stringValue
    }

    public var name: String {
        get { fields["name"]?.stringValue ?? "" }
        set { fields["name"] = .string(newValue) }
    }

    public var icon: String? {
        get { fields["icon"]?.stringValue }
        set { fields["icon"] = newValue.flatMap { $0.isEmpty ? nil : .string($0) } }
    }

    /// The state each entity is put in: a state's text, or a mapping with `state` and attributes.
    public var entities: [String: HADashboardValue] {
        get { fields["entities"]?.objectValue ?? [:] }
        set { fields["entities"] = .object(newValue) }
    }

    /// The entities added on their own (`metadata.<entity>.entity_only`), not with their device.
    public var entityOnly: Set<String> {
        Set((fields["metadata"]?.objectValue ?? [:]).filter { $0.value["entity_only"]?.boolValue == true }.keys)
    }

    /// The state the scene puts an entity in, as text: the frontend's `normalizeSceneEntityState`,
    /// which reads a boolean (an unquoted `on` in a file) as on or off. `nil` when the scene holds
    /// none the server would take.
    public func state(of entityId: String) -> String? {
        guard let entity = entities[entityId] else {
            return nil
        }
        let state = entity.objectValue.map { $0["state"] ?? .null } ?? entity
        switch state {
        case let .bool(isOn): return isOn ? "on" : "off"
        case let .string(text): return text
        default: return nil
        }
    }

    /// Adds an entity with the state it is in now, on its own or as part of a device.
    public mutating func add(entityId: String, state: HADashboardValue, entityOnly: Bool) {
        entities[entityId] = state
        guard entityOnly else {
            return
        }
        var metadata = fields["metadata"]?.objectValue ?? [:]
        metadata[entityId] = ["entity_only": true]
        fields["metadata"] = .object(metadata)
    }

    public mutating func remove(entityId: String) {
        entities[entityId] = nil
        if var metadata = fields["metadata"]?.objectValue {
            metadata[entityId] = nil
            fields["metadata"] = metadata.isEmpty ? nil : .object(metadata)
        }
    }

    /// The domains whose entities a scene does not hold (`SCENE_IGNORED_DOMAINS`).
    public static let ignoredDomains: Set<String> = [
        "binary_sensor", "button", "configuration", "device_tracker", "event", "image_processing", "infrared",
        "input_button", "persistent_notification", "person", "radio_frequency", "scene", "schedule", "script",
        "sensor", "sun", "update", "weather", "zone",
    ]

    /// What a scene keeps of an entity as it is now: its attributes with its state (the frontend's
    /// `_getCurrentState`).
    public static func snapshot(state: String, attributes: [String: HADashboardValue]) -> HADashboardValue {
        var kept = attributes
        kept["state"] = .string(state)
        return .object(kept)
    }
}
