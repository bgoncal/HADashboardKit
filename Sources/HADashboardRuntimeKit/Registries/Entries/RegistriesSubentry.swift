import Foundation

/// A sub-entry of an integration's entry (`SubEntry` of `config_entries/subentries/list`).
public struct RegistriesSubentry: Identifiable, Equatable, Sendable {
    public let subentryId: String
    public let subentryType: String
    public let title: String
    public let uniqueId: String?

    public var id: String {
        subentryId
    }

    public init(subentryId: String, subentryType: String, title: String, uniqueId: String? = nil) {
        self.subentryId = subentryId
        self.subentryType = subentryType
        self.title = title
        self.uniqueId = uniqueId
    }

    public init?(value: HADashboardValue) {
        guard let subentryId = value["subentry_id"]?.stringValue else {
            return nil
        }
        self.init(
            subentryId: subentryId,
            subentryType: value["subentry_type"]?.stringValue ?? "",
            title: value["title"]?.stringValue ?? "",
            uniqueId: value["unique_id"]?.stringValue
        )
    }

    /// Reads the reply to `config_entries/subentries/list`.
    public static func list(from value: HADashboardValue) -> [RegistriesSubentry] {
        (value.arrayValue ?? []).compactMap(RegistriesSubentry.init(value:))
    }
}
