import Foundation

/// What the menu of an integration's entry sends for its name and its system options
/// (`ha-config-entry-row`'s rename prompt, `dialog-config-entry-system-options`).
public enum RegistriesConfigEntryEditor {
    /// The two switches of the system options, in the dialog's order. Each is the opposite of what
    /// the server keeps: "enable" against its `pref_disable_*`.
    public static let systemOptionsFields: [HADashboardFormField] = [
        HADashboardFormField(name: "enable_new_entities", kind: .selector(.boolean)),
        HADashboardFormField(name: "enable_polling", kind: .selector(.boolean)),
    ]

    public static func systemOptionsLabels(_ strings: RegistriesEntryStrings) -> [String: String] {
        [
            "enable_new_entities": strings.enableNewEntitiesLabel,
            "enable_polling": strings.enablePollingLabel,
        ]
    }

    /// What each switch is for, said with the integration's name.
    public static func systemOptionsHelpers(_ strings: RegistriesEntryStrings, integration: String)
        -> [String: String] {
        [
            "enable_new_entities": strings.enableNewEntitiesDescription(integration),
            "enable_polling": strings.enablePollingDescription(integration),
        ]
    }

    /// What the system options start with.
    public static func systemOptionsData(of details: RegistriesConfigEntryDetails) -> [String: HADashboardValue] {
        [
            "enable_new_entities": .bool(!details.disablesNewEntities),
            "enable_polling": .bool(!details.disablesPolling),
        ]
    }

    /// `config_entries/update` with both preferences, as the dialog always sends them.
    public static func systemOptionsRequest(
        _ data: [String: HADashboardValue],
        entryId: String
    ) -> RegistriesServerRequest {
        .updateConfigEntry(entryId: entryId, changes: [
            "pref_disable_new_entities": .bool(!(data["enable_new_entities"]?.boolValue ?? true)),
            "pref_disable_polling": .bool(!(data["enable_polling"]?.boolValue ?? true)),
        ])
    }

    /// `config_entries/update` with the name as it was typed.
    public static func renameRequest(_ title: String, entryId: String) -> RegistriesServerRequest {
        .updateConfigEntry(entryId: entryId, changes: ["title": .string(title)])
    }

    /// `config_entries/subentries/update` with the name as it was typed.
    public static func renameRequest(_ title: String, entryId: String, subentryId: String)
        -> RegistriesServerRequest {
        .updateSubentry(entryId: entryId, subentryId: subentryId, changes: ["title": .string(title)])
    }

    /// What starts the flow that sets an entry up again: `createConfigFlow` with the integration
    /// and the entry's id.
    public static func reconfigureRequest(domain: String, entryId: String) -> DataEntryFlowServerRequest {
        .create(type: .configFlow, body: ["handler": .string(domain), "entry_id": .string(entryId)])
    }
}
