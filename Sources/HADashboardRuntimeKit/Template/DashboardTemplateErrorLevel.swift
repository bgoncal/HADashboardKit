import Foundation

/// How bad a template's error is, as the server's `render_template` names it (`RenderTemplateError`).
public enum DashboardTemplateErrorLevel: String, CaseIterable, Sendable {
    /// The template could not be rendered.
    case error = "ERROR"
    /// It rendered, but something in it is not right.
    case warning = "WARNING"
    /// One the server added after this was written: said as an error.
    case unknown

    public init(value: String?) {
        self = value.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// Whether it is said as a warning rather than an error.
    public var isWarning: Bool {
        self == .warning
    }
}
