import Foundation

/// Where a template stands while the server renders it: the text it last rendered to, and the
/// error to say, as the frontend's `hui-markdown-card` keeps them.
public struct DashboardTemplateState: Equatable, Sendable {
    /// The text it last rendered to. `nil` until the server has rendered it.
    public private(set) var rendered: String?
    /// The error to say beside it: the latest error, or the latest warning while there is none.
    public private(set) var error: DashboardTemplateError?

    public init(rendered: String? = nil, error: DashboardTemplateError? = nil) {
        self.rendered = rendered
        self.error = error
    }

    /// Takes a message of the subscription.
    public mutating func apply(_ result: DashboardTemplateResult) {
        switch result {
        case let .rendered(text):
            rendered = text
        case let .error(error):
            // A warning does not hide an error: the frontend shows the latest error, or a warning
            // if there are no errors.
            if !error.level.isWarning || self.error?.level.isWarning != false {
                self.error = error
            }
        }
    }
}
