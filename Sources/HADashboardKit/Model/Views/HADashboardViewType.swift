import Foundation

/// How a view lays out its content: the view's `type`.
public enum HADashboardViewType: String, Equatable, Sendable {
    /// Sections of cards on a twelve-column grid. What every generated dashboard uses.
    case sections
    /// Cards flowed into columns by their size. What a view with cards and no type is.
    case masonry
    /// One card filling the view.
    case panel
    /// Two columns, one wide and one narrow.
    case sidebar
    case unknown

    /// `getViewType` (`src/panels/lovelace/views/get-view-type.ts`).
    public init(value: HADashboardValue) {
        if let type = value["type"]?.stringValue {
            self = HADashboardViewType(rawValue: type) ?? .unknown
        } else if value["panel"]?.boolValue == true {
            self = .panel
        } else if value["sections"] == nil, value["cards"] != nil {
            self = .masonry
        } else {
            self = .sections
        }
    }
}
