import Foundation

/// The dialog that adds application credentials (`dialog-add-application-credential`): its fields
/// and what it sends.
public enum RegistriesApplicationCredentialEditor {
    /// The address of what Home Assistant's website says of application credentials.
    public static let documentationURL = URL(
        string: "https://www.home-assistant.io/integrations/application_credentials"
    )

    /// The integration, the name, the client id and the client secret, in the dialog's order, all
    /// required.
    ///
    /// - Parameter integrations: The integrations that take credentials, each with its name.
    public static func fields(integrations: [(domain: String, name: String)]) -> [HADashboardFormField] {
        let options = integrations
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map { HADashboardSelectOption(value: $0.domain, label: $0.name) }
        return [
            HADashboardFormField(
                name: "domain",
                kind: .selector(.select(HADashboardSelectSelector(options: options, mode: .dropdown))),
                isRequired: true
            ),
            HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(
                name: "client_id",
                kind: .selector(.text(HADashboardTextSelector(autocomplete: "off"))),
                isRequired: true
            ),
            HADashboardFormField(
                name: "client_secret",
                kind: .selector(.text(HADashboardTextSelector(type: .password))),
                isRequired: true
            ),
        ]
    }

    public static func labels(_ strings: RegistriesEntryStrings) -> [String: String] {
        [
            "domain": strings.credentialIntegration,
            "name": strings.credentialName,
            "client_id": strings.credentialClientId,
            "client_secret": strings.credentialClientSecret,
        ]
    }

    public static func helpers(_ strings: RegistriesEntryStrings) -> [String: String] {
        [
            "client_id": strings.credentialClientIdHelper,
            "client_secret": strings.credentialClientSecretHelper,
        ]
    }

    /// `application_credentials/create` with the values as they were typed. `nil` while one is
    /// missing: the dialog does not send then.
    public static func request(_ data: [String: HADashboardValue]) -> RegistriesServerRequest? {
        guard let domain = data["domain"]?.stringValue, !domain.isEmpty,
              let name = data["name"]?.stringValue, !name.isEmpty,
              let clientId = data["client_id"]?.stringValue, !clientId.isEmpty,
              let clientSecret = data["client_secret"]?.stringValue, !clientSecret.isEmpty else {
            return nil
        }
        return .createApplicationCredential(domain: domain, clientId: clientId, clientSecret: clientSecret, name: name)
    }
}
