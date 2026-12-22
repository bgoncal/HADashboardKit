import Foundation

/// An OAuth application's credentials an integration logs in with (`ApplicationCredential` of
/// `application_credentials/list`). Its secret is not kept: no page shows it.
public struct RegistriesApplicationCredential: Identifiable, Equatable, Sendable {
    public let id: String
    /// The integration the credentials are for.
    public let domain: String
    public let clientId: String
    public let name: String?
    public let authDomain: String?

    public init(id: String, domain: String, clientId: String, name: String? = nil, authDomain: String? = nil) {
        self.id = id
        self.domain = domain
        self.clientId = clientId
        self.name = name
        self.authDomain = authDomain
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue, let domain = value["domain"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            domain: domain,
            clientId: value["client_id"]?.stringValue ?? "",
            name: value["name"]?.stringValue,
            authDomain: value["auth_domain"]?.stringValue
        )
    }

    /// Reads the reply to `application_credentials/list`.
    public static func list(from value: HADashboardValue) -> [RegistriesApplicationCredential] {
        (value.arrayValue ?? []).compactMap(RegistriesApplicationCredential.init(value:))
    }

    /// The credentials by their name, as the page's table starts sorted; those with no name last.
    public static func sorted(_ credentials: [RegistriesApplicationCredential]) -> [RegistriesApplicationCredential] {
        credentials.sorted { lhs, rhs in
            switch (lhs.name, rhs.name) {
            case let (lhsName?, rhsName?):
                lhsName.localizedStandardCompare(rhsName) == .orderedAscending
            case (.some, nil):
                true
            default:
                false
            }
        }
    }

    /// The id of the credentials an entry was set up with, from the reply to
    /// `application_credentials/config_entry`: what deleting the entry offers to delete too.
    public static func credentialsId(ofEntry answer: HADashboardValue) -> String? {
        answer["application_credentials_id"]?.stringValue
    }
}
