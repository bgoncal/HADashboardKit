import Foundation

/// What the server said went wrong with a template it was rendering.
public struct DashboardTemplateError: Equatable, Sendable {
    public let message: String
    public let level: DashboardTemplateErrorLevel

    public init(message: String, level: DashboardTemplateErrorLevel) {
        self.message = message
        self.level = level
    }
}
