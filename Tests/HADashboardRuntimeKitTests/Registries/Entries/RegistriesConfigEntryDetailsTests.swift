import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// An integration's entry in full, and the menu decided on it: `src/data/config_entries.ts`,
/// `ha-config-entry-row`.
struct RegistriesConfigEntryDetailsTests {
    private let hue: HADashboardValue = [
        "entry_id": "hue", "domain": "hue", "title": "Hue Bridge", "source": "zeroconf", "state": "loaded",
        "supports_options": true, "supports_remove_device": true, "supports_unload": true,
        "supports_reconfigure": true, "supported_subentry_types": ["group": ["supports_reconfigure": false]],
        "num_subentries": 2, "pref_disable_new_entities": true, "pref_disable_polling": false,
        "disabled_by": .null, "reason": .null,
    ]

    private func details(
        state: ConfigEntryState = .loaded,
        source: String = "user",
        disabledBy: RegistryDisabler? = nil,
        supportsUnload: Bool = true,
        supportsReconfigure: Bool = false
    ) -> RegistriesConfigEntryDetails {
        RegistriesConfigEntryDetails(
            entry: ConfigEntry(
                entryId: "e", domain: "hue", title: "Hue", source: source, state: state,
                isDisabled: disabledBy != nil
            ),
            disabledBy: disabledBy,
            supportsUnload: supportsUnload,
            supportsReconfigure: supportsReconfigure
        )
    }

    @Test func anEntryIsReadAsListedOrUnderConfigEntry() {
        for value in [hue, ["config_entry": hue], ["require_restart": false, "config_entry": hue]] {
            let details = RegistriesConfigEntryDetails(value: value)
            #expect(details?.id == "hue")
            #expect(details?.entry.title == "Hue Bridge")
            #expect(details?.entry.supportsOptions == true)
            #expect(details?.disabledBy == nil)
            #expect(details?.supportsUnload == true)
            #expect(details?.supportsReconfigure == true)
            #expect(details?.supportsRemoveDevice == true)
            #expect(details?.supportedSubentryTypes == ["group"])
            #expect(details?.subentryCount == 2)
            #expect(details?.disablesNewEntities == true)
            #expect(details?.disablesPolling == false)
        }
        #expect(RegistriesConfigEntryDetails(value: ["domain": "hue"]) == nil)
        #expect(RegistriesConfigEntryDetails.list(from: [hue, "nothing"]).count == 1)
        let disabled = RegistriesConfigEntryDetails(value: hue.merging(["disabled_by": "user"]))
        #expect(disabled?.disabledBy == .user)
        #expect(disabled?.entry.isDisabled == true)
    }

    @Test func theServerSaysWhenItHasToRestart() {
        #expect(RegistriesConfigEntryDetails.requiresRestart(["require_restart": true]))
        #expect(!RegistriesConfigEntryDetails.requiresRestart(["require_restart": false]))
        #expect(!RegistriesConfigEntryDetails.requiresRestart(.null))
    }

    @Test func theRequestsAreTheFrontends() {
        #expect(RegistriesServerRequest.configEntry(entryId: "hue").command == "config_entries/get_single")
        #expect(RegistriesServerRequest.configEntry(entryId: "hue").data == ["entry_id": "hue"])
        #expect(RegistriesServerRequest.disableConfigEntry(entryId: "hue").data == [
            "entry_id": "hue", "disabled_by": "user",
        ])
        #expect(RegistriesServerRequest.enableConfigEntry(entryId: "hue").data == .object([
            "entry_id": "hue", "disabled_by": .null,
        ]))
        #expect(RegistriesServerRequest.reloadConfigEntry(entryId: "hue").method == .post)
        #expect(RegistriesServerRequest.reloadConfigEntry(entryId: "hue").path
            == "config/config_entries/entry/hue/reload")
        #expect(RegistriesServerRequest.deleteConfigEntry(entryId: "hue").method == .delete)
        #expect(RegistriesServerRequest.deleteConfigEntry(entryId: "hue").path == "config/config_entries/entry/hue")
        #expect(RegistriesServerRequest.diagnosticsPath(entryId: "hue") == "/api/diagnostics/config_entry/hue")
    }

    @Test func theMenuIsTheFrontendsInItsOrder() {
        #expect(RegistriesConfigEntryAction.allCases.map(\.rawValue) == [
            "reload", "rename", "copy", "diagnostics", "reconfigure", "system_options", "enable", "disable",
            "delete",
        ])
        #expect(RegistriesConfigEntryAction.allCases.filter(\.isBelowDivider) == [
            .diagnostics, .reconfigure, .systemOptions, .enable, .disable, .delete,
        ])
        #expect(RegistriesConfigEntryAction.allCases.filter(\.isDestructive) == [.disable, .delete])
        let all = RegistriesConfigEntryAction.actions(for: details(supportsReconfigure: true), hasDiagnostics: true)
        #expect(all == [.reload, .rename, .copy, .diagnostics, .reconfigure, .systemOptions, .disable, .delete])
    }

    @Test func eachActionIsOfferedWhenTheFrontendOffersIt() {
        func actions(_ details: RegistriesConfigEntryDetails, diagnostics: Bool = false)
            -> [RegistriesConfigEntryAction] {
            RegistriesConfigEntryAction.actions(for: details, hasDiagnostics: diagnostics)
        }
        // Reload: not disabled, a state it recovers from, an integration that unloads, not the system's.
        #expect(actions(details()).contains(.reload))
        #expect(actions(details(state: .setupRetry)).contains(.reload))
        #expect(actions(details(state: .setupError)).contains(.reload))
        #expect(actions(details(state: .notLoaded)).contains(.reload))
        #expect(!actions(details(state: .migrationError)).contains(.reload))
        #expect(!actions(details(state: .failedUnload)).contains(.reload))
        #expect(!actions(details(state: .setupInProgress)).contains(.reload))
        #expect(!actions(details(supportsUnload: false)).contains(.reload))
        #expect(!actions(details(source: "system")).contains(.reload))
        #expect(!actions(details(disabledBy: .user)).contains(.reload))
        // Diagnostics: an integration that hands them out, and a loaded entry.
        #expect(actions(details(), diagnostics: true).contains(.diagnostics))
        #expect(!actions(details(state: .setupRetry), diagnostics: true).contains(.diagnostics))
        #expect(!actions(details()).contains(.diagnostics))
        // Reconfigure: an integration that takes it, not disabled, not the system's.
        #expect(actions(details(supportsReconfigure: true)).contains(.reconfigure))
        #expect(!actions(details(disabledBy: .user, supportsReconfigure: true)).contains(.reconfigure))
        #expect(!actions(details(source: "system", supportsReconfigure: true)).contains(.reconfigure))
        // Enable for what the user disabled, else disable, and delete: never for the system's.
        #expect(actions(details(disabledBy: .user)) == [.rename, .copy, .systemOptions, .enable, .delete])
        #expect(actions(details(source: "system")) == [.rename, .copy, .systemOptions])
    }

    @Test func theSystemOptionsAreTheOppositeOfWhatTheServerKeeps() {
        #expect(RegistriesConfigEntryEditor.systemOptionsFields.map(\.name) == [
            "enable_new_entities", "enable_polling",
        ])
        #expect(RegistriesConfigEntryEditor.systemOptionsFields.allSatisfy { $0.kind == .selector(.boolean) })
        let read = RegistriesConfigEntryDetails(value: hue)
        let data = read.map(RegistriesConfigEntryEditor.systemOptionsData(of:))
        #expect(data == ["enable_new_entities": false, "enable_polling": true])
        let request = RegistriesConfigEntryEditor.systemOptionsRequest(
            ["enable_new_entities": true, "enable_polling": false],
            entryId: "hue"
        )
        #expect(request.command == "config_entries/update")
        #expect(request.data == [
            "entry_id": "hue", "pref_disable_new_entities": false, "pref_disable_polling": true,
        ])
        let strings = RegistriesEntryStrings()
        #expect(RegistriesConfigEntryEditor.systemOptionsLabels(strings) == [
            "enable_new_entities": "Enable newly added entities",
            "enable_polling": "Enable polling for changes",
        ])
        #expect(RegistriesConfigEntryEditor.systemOptionsHelpers(strings, integration: "Philips Hue") == [
            "enable_new_entities": "If newly discovered entities for Philips Hue should be automatically enabled.",
            "enable_polling": "If Home Assistant should automatically poll Philips Hue entities for state changes.",
        ])
        #expect(strings.systemOptionsTitle("Philips Hue") == "System options for Philips Hue")
    }

    @Test func renamingAndSettingUpAgainSendWhatTheFrontendSends() {
        #expect(RegistriesConfigEntryEditor.renameRequest("Bridge", entryId: "hue").data == [
            "entry_id": "hue", "title": "Bridge",
        ])
        let subentry = RegistriesConfigEntryEditor.renameRequest("Lights", entryId: "zha", subentryId: "group")
        #expect(subentry.command == "config_entries/subentries/update")
        #expect(subentry.data == ["entry_id": "zha", "subentry_id": "group", "title": "Lights"])
        let flow = RegistriesConfigEntryEditor.reconfigureRequest(domain: "hue", entryId: "01HUE")
        #expect(flow.method == .post)
        #expect(flow.path == "config/config_entries/flow")
        #expect(flow.body == ["handler": "hue", "entry_id": "01HUE"])
    }

    @Test func theWordsAreTheMenus() {
        let strings = RegistriesEntryStrings()
        #expect(RegistriesConfigEntryAction.allCases.map(strings.action) == [
            "Reload", "Rename", "Copy entry ID", "Download diagnostics", "Reconfigure", "System options", "Enable",
            "Disable", "Delete",
        ])
        #expect(strings.disableConfirmTitle("Hue Bridge") == "Disable Hue Bridge?")
        #expect(strings.deleteConfirmTitle("Hue Bridge") == "Delete Hue Bridge?")
    }
}
