import HADashboardKit

/// Why a configuration can only be edited as YAML.
public struct DashboardConfigFormProblem: Error, Equatable {
    public enum Reason: Equatable, Sendable {
        /// Nothing says what it is.
        case missingType
        /// There is no visual editor for the type: one of the frontend's own that has none, or a
        /// custom one.
        case noEditor(type: String)
        case missing(key: String)
        case wrongType(key: String, expected: DashboardConfigValueKind, value: HADashboardValue)
        case unknownMediaQuery
        /// A location condition that names its zones in the old way and in the new one.
        case locationsCombined
    }

    public let reason: Reason

    public init(_ reason: Reason) {
        self.reason = reason
    }

    /// What is said of it, in the frontend's words.
    public func text(_ words: DashboardFrontendWords) -> String {
        switch reason {
        case .missingType:
            return words.text("ui.errors.config.no_type_provided")
        case let .noEditor(type):
            return words.text("ui.errors.config.visual_editor_not_supported_reason_type", ["type": type])
        case let .missing(key):
            return words.text("ui.errors.config.key_missing", ["key": key])
        case let .wrongType(key, expected, value):
            return words.text("ui.errors.config.key_wrong_type", [
                "key": key,
                "type_correct": expected.rawValue,
                "type_wrong": DashboardConfigValueKind(value).rawValue,
            ])
        case .unknownMediaQuery:
            return words.text("ui.errors.config.media_query_not_supported")
        case .locationsCombined:
            return words.text("ui.errors.config.location_locations_combined")
        }
    }
}
