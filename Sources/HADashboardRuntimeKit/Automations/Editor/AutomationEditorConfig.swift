import Foundation

/// The configuration of an automation or a script as its editor holds it: everything the server
/// wrote, under its keys, with typed access to what the editor edits. What the editor does not
/// know is kept and written back as it was.
///
/// An automation's lists are `triggers`, `conditions` and `actions`; a script's is `sequence`, and
/// it has an `icon` and `fields`.
public struct AutomationEditorConfig: Equatable, Sendable {
    /// Whether this is an automation's configuration or a script's.
    public let kind: ConfigAutomationKind
    /// The configuration as written, under its keys.
    public var fields: [String: HADashboardValue]
    /// Whether a deprecated option was replaced on reading, which is only kept once saved.
    public var migratedDeprecated: Bool

    /// Reads a configuration as the server writes it, brought to the shape the editor edits.
    public init(kind: ConfigAutomationKind, value: HADashboardValue) {
        self.kind = kind
        let migrated = kind == .script
            ? AutomationConfigMigration.script(value)
            : AutomationConfigMigration.automation(value)
        self.fields = migrated.config
        self.migratedDeprecated = migrated.deprecated
    }

    /// What a new automation or script starts with (the editors' `baseConfig`), over which comes
    /// what it is made from: another one's configuration, a blueprint to use.
    public static func new(kind: ConfigAutomationKind, initial: HADashboardValue? = nil) -> AutomationEditorConfig {
        var base: [String: HADashboardValue] = kind == .script ? [:] : ["description": ""]
        if initial?["use_blueprint"] == nil {
            if kind == .script {
                base["sequence"] = []
            } else {
                base["mode"] = "single"
                base["triggers"] = []
                base["conditions"] = []
                base["actions"] = []
            }
        }
        var config = AutomationEditorConfig(kind: kind, value: initial ?? .object([:]))
        config.fields.merge(base) { own, _ in own }
        return config
    }

    /// The configuration as it is saved.
    public var value: HADashboardValue {
        .object(fields)
    }

    /// The configuration another one is made from (`duplicate`): without its id and, unless it is
    /// kept, its name.
    public func duplicate(keepingAlias: Bool = false) -> HADashboardValue {
        var copy = fields
        copy["id"] = nil
        if !keepingAlias {
            copy["alias"] = nil
        }
        return .object(copy)
    }

    /// The name the dialog that names it starts with: its own, or for one that has none yet (a new
    /// one, a duplicate, whose name the frontend drops) the editors' default, "New automation"
    /// (`automation-save-dialog`: `config.alias || default_name`).
    public func nameToSave(default defaultName: String) -> String {
        alias ?? defaultName
    }

    private func text(_ key: String) -> String? {
        fields[key]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }

    private mutating func setText(_ key: String, _ value: String?, keepsEmpty: Bool = false) {
        if let value, keepsEmpty || !value.isEmpty {
            fields[key] = .string(value)
        } else {
            fields[key] = nil
        }
    }

    public var id: String? {
        text("id")
    }

    public var alias: String? {
        get { text("alias") }
        set { setText("alias", newValue) }
    }

    public var description: String? {
        get { text("description") }
        set { setText("description", newValue, keepsEmpty: kind == .automation) }
    }

    /// A script's icon, `mdi:…`.
    public var icon: String? {
        get { text("icon") }
        set { setText("icon", newValue) }
    }

    public var mode: AutomationMode {
        get { AutomationMode(fields["mode"]?.stringValue) }
        set {
            fields["mode"] = .string(newValue.rawValue)
            if !newValue.hasMax {
                fields["max"] = nil
            }
        }
    }

    /// How many runs a queued or parallel mode allows; the server's ten when not said.
    public var max: Int? {
        get { fields["max"]?.intValue }
        set { fields["max"] = newValue.map { .number(Double($0)) } }
    }

    /// The blueprint the automation or script is made from, when it is.
    public var blueprint: AutomationBlueprintUse? {
        get { AutomationBlueprintUse(fields["use_blueprint"]) }
        set { fields["use_blueprint"] = newValue?.value }
    }

    /// The list of elements under a key: what is written there, a single element as a list of one.
    public subscript(list key: String) -> [HADashboardValue] {
        get {
            guard let value = fields[key], !value.isNull else {
                return []
            }
            return value.arrayValue ?? [value]
        }
        set { fields[key] = .array(newValue) }
    }

    /// The keys of the lists the editor shows, with the kind of element each holds.
    public var lists: [(key: String, kind: AutomationElementKind)] {
        kind == .script
            ? [("sequence", .action)]
            : [("triggers", .trigger), ("conditions", .condition), ("actions", .action)]
    }

    /// A script's fields, by key.
    public var scriptFields: [ScriptField] {
        get {
            (fields["fields"]?.objectValue ?? [:])
                .map { ScriptField(key: $0.key, value: $0.value) }
                .sorted { $0.key < $1.key }
        }
        set {
            fields["fields"] = newValue.isEmpty
                ? nil
                : .object(Dictionary(newValue.map { ($0.key, $0.value) }) { first, _ in first })
        }
    }

    /// What `validate_config` is asked to check: the lists that are there, under the names it
    /// knows them by (a script's `sequence` is its `actions`).
    public var validationRequest: AutomationsServerRequest {
        if kind == .script {
            return .validate(triggers: nil, conditions: nil, actions: fields["sequence"])
        }
        return .validate(triggers: fields["triggers"], conditions: fields["conditions"], actions: fields["actions"])
    }
}
