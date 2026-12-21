import Foundation

/// What kind of text a text selector takes: `type` of the frontend's `StringSelector`, the HTML
/// input types.
public enum HADashboardTextSelectorType: String, CaseIterable, Sendable {
    case number
    case text
    case search
    case tel
    case url
    case email
    case password
    case date
    case month
    case week
    case time
    case datetimeLocal = "datetime-local"
    case color
    case unknown
}
