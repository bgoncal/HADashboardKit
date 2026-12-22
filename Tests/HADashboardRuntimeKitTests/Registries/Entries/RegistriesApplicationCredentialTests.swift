import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Application credentials: `src/data/application_credential.ts`,
/// `dialog-add-application-credential`.
struct RegistriesApplicationCredentialTests {
    @Test func credentialsAreReadWithoutTheirSecret() {
        let list = RegistriesApplicationCredential.list(from: [
            [
                "id": "spotify_1", "domain": "spotify", "client_id": "abc", "client_secret": "s", "name": "Spotify",
                "auth_domain": "spotify",
            ],
            ["id": "google_1", "domain": "google", "client_id": "def", "client_secret": "s"],
            ["domain": "nest"],
        ])
        #expect(list == [
            RegistriesApplicationCredential(
                id: "spotify_1", domain: "spotify", clientId: "abc", name: "Spotify", authDomain: "spotify"
            ),
            RegistriesApplicationCredential(id: "google_1", domain: "google", clientId: "def"),
        ])
        let more = list + [RegistriesApplicationCredential(id: "a", domain: "nest", clientId: "x", name: "Nest")]
        #expect(RegistriesApplicationCredential.sorted(more).map(\.id) == ["a", "spotify_1", "google_1"])
        #expect(RegistriesApplicationCredential.credentialsId(ofEntry: ["application_credentials_id": "x"]) == "x")
        #expect(RegistriesApplicationCredential.credentialsId(ofEntry: [:]) == nil)
    }

    @Test func theConfigNamesTheIntegrationsAndFillsTheirDescriptions() {
        let config = RegistriesApplicationCredentialsConfig(value: [
            "domains": ["google", "spotify"],
            "integrations": [
                "spotify": [:],
                "google": ["description_placeholders": ["more_info_url": "https://example.com"]],
            ],
        ])
        #expect(config?.domains == ["google", "spotify"])
        #expect(config?.integrations["google"] == ["more_info_url": "https://example.com"])
        let translations = [
            "component.google.application_credentials.description": "Follow the [instructions]({more_info_url}).",
        ]
        #expect(config?.description(of: "google", translations: translations)
            == "Follow the [instructions](https://example.com).")
        #expect(config?.description(of: "spotify", translations: translations) == nil)
        #expect(RegistriesApplicationCredentialsConfig(value: .null) == nil)
    }

    @Test func theDialogsFieldsAreInItsOrderAndAllRequired() {
        let fields = RegistriesApplicationCredentialEditor.fields(
            integrations: [("spotify", "Spotify"), ("google", "Google Calendar")]
        )
        #expect(fields.map(\.name) == ["domain", "name", "client_id", "client_secret"])
        #expect(fields.allSatisfy { $0.isRequired })
        #expect(fields[0].kind == .selector(.select(HADashboardSelectSelector(
            options: [
                HADashboardSelectOption(value: "google", label: "Google Calendar"),
                HADashboardSelectOption(value: "spotify", label: "Spotify"),
            ],
            mode: .dropdown
        ))))
        #expect(fields[1].kind == .selector(.text(HADashboardTextSelector())))
        #expect(fields[3].kind == .selector(.text(HADashboardTextSelector(type: .password))))
        let strings = RegistriesEntryStrings()
        #expect(RegistriesApplicationCredentialEditor.labels(strings) == [
            "domain": "Integration", "name": "Name", "client_id": "OAuth client ID",
            "client_secret": "OAuth client secret",
        ])
        #expect(RegistriesApplicationCredentialEditor.helpers(strings) == [
            "client_id": "Public identifier of the OAuth application",
            "client_secret": "Secret of the OAuth application",
        ])
        #expect(RegistriesApplicationCredentialEditor.documentationURL?.absoluteString
            == "https://www.home-assistant.io/integrations/application_credentials")
    }

    @Test func creatingSendsWhatTheDialogSendsOnceEverythingIsFilledIn() {
        let data: [String: HADashboardValue] = [
            "domain": "spotify", "name": "Spotify at home", "client_id": "abc", "client_secret": "shh",
        ]
        let request = RegistriesApplicationCredentialEditor.request(data)
        #expect(request?.command == "application_credentials/create")
        #expect(request?.data == [
            "domain": "spotify", "client_id": "abc", "client_secret": "shh", "name": "Spotify at home",
        ])
        for missing in ["domain", "name", "client_id", "client_secret"] {
            var incomplete = data
            incomplete[missing] = ""
            #expect(RegistriesApplicationCredentialEditor.request(incomplete) == nil)
            incomplete[missing] = nil
            #expect(RegistriesApplicationCredentialEditor.request(incomplete) == nil)
        }
        #expect(RegistriesServerRequest.applicationCredentials.command == "application_credentials/list")
        #expect(RegistriesServerRequest.applicationCredentialsConfig.command == "application_credentials/config")
        let delete = RegistriesServerRequest.deleteApplicationCredential(id: "spotify_1")
        #expect(delete.command == "application_credentials/delete")
        #expect(delete.data == ["application_credentials_id": "spotify_1"])
        #expect(delete.isDestructive)
        #expect(RegistriesServerRequest.applicationCredentialsConfigEntry(entryId: "e").data == [
            "config_entry_id": "e",
        ])
    }
}
