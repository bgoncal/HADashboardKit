import Foundation

/// An integration's entry: one account, hub or service the integration was set up with
/// (`ConfigEntry` of `config_entries/get`).
public struct ConfigEntry: Identifiable, Equatable, Sendable {
    public var id: String {
        entryId
    }

    public let entryId: String
    public let domain: String
    public let title: String
    /// How it was set up: `user`, `zeroconf`, `ignore`…
    public let source: String
    public let state: ConfigEntryState
    public let isDisabled: Bool
    /// What went wrong, as the integration says it.
    public let reason: String?
    public let supportsOptions: Bool

    public init(
        entryId: String,
        domain: String,
        title: String,
        source: String = "user",
        state: ConfigEntryState = .loaded,
        isDisabled: Bool = false,
        reason: String? = nil,
        supportsOptions: Bool = false
    ) {
        self.entryId = entryId
        self.domain = domain
        self.title = title
        self.source = source
        self.state = state
        self.isDisabled = isDisabled
        self.reason = reason
        self.supportsOptions = supportsOptions
    }

    public init?(value: HADashboardValue) {
        guard let entryId = value["entry_id"]?.stringValue, let domain = value["domain"]?.stringValue else {
            return nil
        }
        self.init(
            entryId: entryId,
            domain: domain,
            title: value["title"]?.stringValue ?? domain,
            source: value["source"]?.stringValue ?? "user",
            state: ConfigEntryState(value: value["state"]?.stringValue),
            isDisabled: value["disabled_by"]?.stringValue != nil,
            reason: value["reason"]?.stringValue,
            supportsOptions: value["supports_options"]?.boolValue ?? false
        )
    }

    /// Reads the reply to `config_entries/get`.
    public static func list(from value: HADashboardValue) -> [ConfigEntry] {
        (value.arrayValue ?? []).compactMap(ConfigEntry.init(value:))
    }

    /// Whether the user ignored what was discovered, rather than set it up.
    public var isIgnored: Bool {
        source == "ignore"
    }
}
