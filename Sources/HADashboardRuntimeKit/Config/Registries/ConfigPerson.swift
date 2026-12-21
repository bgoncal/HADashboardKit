import Foundation

/// A person (`Person` of `person/list`), set up in the interface or in YAML.
public struct ConfigPerson: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let userId: String?
    public let picture: String?
    public let deviceTrackers: [String]
    /// Set up in YAML, which the interface cannot change.
    public let isFromYAML: Bool

    public init(
        id: String,
        name: String,
        userId: String? = nil,
        picture: String? = nil,
        deviceTrackers: [String] = [],
        isFromYAML: Bool = false
    ) {
        self.id = id
        self.name = name
        self.userId = userId
        self.picture = picture
        self.deviceTrackers = deviceTrackers
        self.isFromYAML = isFromYAML
    }

    public init?(value: HADashboardValue, isFromYAML: Bool) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? id,
            userId: value["user_id"]?.stringValue,
            picture: value["picture"]?.stringValue,
            deviceTrackers: value["device_trackers"]?.stringArrayValue ?? [],
            isFromYAML: isFromYAML
        )
    }

    /// Reads the reply to `person/list`: those of the interface, then those of YAML, each sorted
    /// by name as the people page sorts them.
    public static func list(from value: HADashboardValue) -> [ConfigPerson] {
        let byName: (ConfigPerson, ConfigPerson) -> Bool = {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
        let storage = (value["storage"]?.arrayValue ?? []).compactMap { ConfigPerson(value: $0, isFromYAML: false) }
        let yaml = (value["config"]?.arrayValue ?? []).compactMap { ConfigPerson(value: $0, isFromYAML: true) }
        return storage.sorted(by: byName) + yaml.sorted(by: byName)
    }
}
