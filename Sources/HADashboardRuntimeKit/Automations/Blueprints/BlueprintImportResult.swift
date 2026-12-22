import Foundation

/// What `blueprint/import` answers (`BlueprintImportResult`): a blueprint read from an address,
/// not kept yet.
public struct BlueprintImportResult: Equatable, Sendable {
    /// The path the server suggests keeping it under, without its extension.
    public let suggestedFilename: String
    /// The blueprint's YAML, as fetched.
    public let rawData: String
    /// Whether a blueprint is already kept under the suggested path, which importing overrides.
    public let exists: Bool
    public let blueprint: Blueprint
    /// Why the blueprint cannot be imported on this server; `nil` when it can.
    public let validationErrors: [String]?

    public init(
        suggestedFilename: String,
        rawData: String,
        exists: Bool,
        blueprint: Blueprint,
        validationErrors: [String]? = nil
    ) {
        self.suggestedFilename = suggestedFilename
        self.rawData = rawData
        self.exists = exists
        self.blueprint = blueprint
        self.validationErrors = validationErrors
    }

    /// Reads the answer. `nil` when it does not hold a blueprint.
    public init?(_ value: HADashboardValue) {
        guard let blueprint = value["blueprint"], blueprint.objectValue != nil else {
            return nil
        }
        let suggested = value["suggested_filename"]?.stringValue ?? ""
        self.init(
            suggestedFilename: suggested,
            rawData: value["raw_data"]?.stringValue ?? "",
            exists: value["exists"]?.boolValue ?? false,
            blueprint: Blueprint(path: suggested, value: blueprint, domain: .unknown),
            validationErrors: value["validation_errors"]?.arrayValue?.compactMap(\.stringValue)
        )
    }

    /// Whether an address is one the frontend imports from without a warning: GitHub and Home
    /// Assistant's own sites (`_isTrustedBlueprintUrl`). No address is trusted, as there is
    /// nothing to warn about.
    public static func isTrusted(url: String?) -> Bool {
        guard let url, !url.isEmpty else {
            return true
        }
        guard let host = URLComponents(string: url)?.host?.lowercased(), !host.isEmpty else {
            return false
        }
        return host == "github.com" || host.hasSuffix(".github.com") || host.hasSuffix(".githubusercontent.com")
            || host == "home-assistant.io" || host.hasSuffix(".home-assistant.io")
    }
}
