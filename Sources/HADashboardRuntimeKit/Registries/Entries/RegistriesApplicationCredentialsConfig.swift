import Foundation

/// The integrations that take application credentials, and what each fills its description with
/// (`ApplicationCredentialsConfig` of `application_credentials/config`).
public struct RegistriesApplicationCredentialsConfig: Equatable, Sendable {
    /// What each integration's description is filled with (`description_placeholders`), by its
    /// domain.
    public let integrations: [String: [String: String]]

    public init(integrations: [String: [String: String]] = [:]) {
        self.integrations = integrations
    }

    public init?(value: HADashboardValue) {
        guard let integrations = value["integrations"]?.objectValue else {
            return nil
        }
        self.init(integrations: integrations.mapValues { integration in
            integration["description_placeholders"]?.objectValue?.compactMapValues(\.stringValue) ?? [:]
        })
    }

    /// The integrations' domains, sorted: the dialog offers the keys of `integrations`.
    public var domains: [String] {
        integrations.keys.sorted()
    }

    /// What an integration says of its credentials: its `application_credentials.description`
    /// among the server's words, filled with its placeholders. `nil` when it says nothing.
    public func description(of domain: String, translations: [String: String]) -> String? {
        guard let template = translations["component.\(domain).application_credentials.description"],
              !template.isEmpty else {
            return nil
        }
        return DataEntryFlowWords.fill(template, with: integrations[domain] ?? [:])
    }
}
