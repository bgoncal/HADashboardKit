import Foundation

/// The options of a select selector. The frontend's `SelectSelector`, and of the button toggle
/// selector, which takes the same options.
public struct HADashboardSelectSelector: Equatable, Sendable {
    public let options: [HADashboardSelectOption]
    public let isMultiple: Bool
    public let allowsCustomValue: Bool
    public let mode: HADashboardSelectSelectorMode?
    public let translationKey: String?
    public let sort: Bool
    public let reorder: Bool
    public let boxMaxColumns: Int?

    public init(
        options: [HADashboardSelectOption],
        isMultiple: Bool = false,
        allowsCustomValue: Bool = false,
        mode: HADashboardSelectSelectorMode? = nil,
        translationKey: String? = nil,
        sort: Bool = false,
        reorder: Bool = false,
        boxMaxColumns: Int? = nil
    ) {
        self.options = options
        self.isMultiple = isMultiple
        self.allowsCustomValue = allowsCustomValue
        self.mode = mode
        self.translationKey = translationKey
        self.sort = sort
        self.reorder = reorder
        self.boxMaxColumns = boxMaxColumns
    }

    init(_ value: HADashboardValue) {
        self.init(
            options: HADashboardSelectOption.options(value["options"]),
            isMultiple: value.flag("multiple"),
            allowsCustomValue: value.flag("custom_value"),
            mode: value["mode"]?.stringValue.map { HADashboardSelectSelectorMode(rawValue: $0) ?? .unknown },
            translationKey: value["translation_key"]?.stringValue,
            sort: value.flag("sort"),
            reorder: value.flag("reorder"),
            boxMaxColumns: value["box_max_columns"]?.intValue
        )
    }

    /// How the options are shown, as the frontend decides: `list` when asked for, or when left out
    /// with fewer than six options; a dropdown otherwise. A custom value or a reorder needs the
    /// dropdown's picker whatever was asked.
    public var resolvedMode: HADashboardSelectSelectorMode {
        if let mode, mode != .unknown {
            if mode == .box, isMultiple || reorder || allowsCustomValue {
                return .dropdown
            }
            if mode == .list, allowsCustomValue || reorder {
                return .dropdown
            }
            return mode
        }
        return options.count < 6 && !allowsCustomValue && !reorder ? .list : .dropdown
    }
}
