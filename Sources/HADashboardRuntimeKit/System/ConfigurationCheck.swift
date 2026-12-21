import Foundation

/// What checking the YAML configuration found (`CheckConfigResult`).
public struct ConfigurationCheck: Equatable, Sendable {
    public var isValid: Bool
    public var errors: String?
    public var warnings: String?

    public init(isValid: Bool, errors: String? = nil, warnings: String? = nil) {
        self.isValid = isValid
        self.errors = errors
        self.warnings = warnings
    }

    /// The result of a `config/core/check_config` answer.
    public init(value: HADashboardValue) {
        self.init(
            isValid: value["result"]?.stringValue == "valid",
            errors: value["errors"]?.stringValue,
            warnings: value["warnings"]?.stringValue
        )
    }

    /// The domains whose YAML can be reloaded without a restart: those with a `reload` action, in
    /// a `get_services` answer (`componentsWithService(hass, "reload")`), by name.
    public static func reloadableDomains(in actions: [ServerAction]) -> [String] {
        actions.filter { $0.service == "reload" }.map(\.domain).sorted()
    }
}
