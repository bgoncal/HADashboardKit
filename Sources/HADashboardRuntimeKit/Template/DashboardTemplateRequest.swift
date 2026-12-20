import Foundation

/// A template to have the server render, and render again whenever what it reads changes: what the
/// frontend's `subscribeRenderTemplate` sends as `render_template`.
public struct DashboardTemplateRequest: Equatable, Sendable {
    /// The Jinja template.
    public let template: String
    /// What the template can read besides the home's states, by name.
    public let variables: [String: HADashboardValue]
    /// The entities whose changes render it again, when the template does not name them, as
    /// written: one id, a list, or ids apart with commas. `nil` for the ones it reads.
    public let entityIds: HADashboardValue?
    /// Whether a variable that is not defined is an error rather than nothing.
    public let strict: Bool
    /// Whether the server says what went wrong while rendering, rather than only logging it.
    public let reportsErrors: Bool

    public init(
        template: String,
        variables: [String: HADashboardValue] = [:],
        entityIds: HADashboardValue? = nil,
        strict: Bool = false,
        reportsErrors: Bool = false
    ) {
        self.template = template
        self.variables = variables
        self.entityIds = entityIds
        self.strict = strict
        self.reportsErrors = reportsErrors
    }

    /// The fields of the `render_template` message, as the server reads them.
    public var data: [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [
            Field.template.rawValue: .string(template),
            Field.variables.rawValue: .object(variables),
            Field.strict.rawValue: .bool(strict),
            Field.reportErrors.rawValue: .bool(reportsErrors),
        ]
        if let entityIds {
            data[Field.entityIds.rawValue] = entityIds
        }
        return data
    }

    /// The same for the same request, whatever order its variables are in: what the text it last
    /// rendered to is kept under (``DashboardContext/renderedTemplates``).
    public var cacheKey: String {
        guard let json = try? JSONSerialization.data(
            withJSONObject: HADashboardValue.object(data).anyValue,
            options: [.sortedKeys]
        ) else {
            return template
        }
        return String(decoding: json, as: UTF8.self)
    }

    /// The fields of a `render_template` message.
    private enum Field: String {
        case template
        case variables
        case entityIds = "entity_ids"
        case strict
        case reportErrors = "report_errors"
    }
}
