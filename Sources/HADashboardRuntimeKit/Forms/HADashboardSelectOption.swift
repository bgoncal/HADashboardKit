import Foundation

/// One option of a select: what choosing it sets, what it is called, and what is said of it. The
/// frontend's `SelectOption`; an option written as a bare string is its own label.
public struct HADashboardSelectOption: Equatable, Sendable {
    public let value: String
    public let label: String
    public let description: String?
    public let isDisabled: Bool

    public init(value: String, label: String, description: String? = nil, isDisabled: Bool = false) {
        self.value = value
        self.label = label
        self.description = description
        self.isDisabled = isDisabled
    }

    /// An option as written: a string, a `{value, label}` mapping, or a `[value, label]` pair as
    /// the forms' `select` writes its options.
    init?(_ value: HADashboardValue) {
        if let pair = value.arrayValue, let first = pair.first?.stringValue {
            self.init(value: first, label: pair.dropFirst().first?.stringValue ?? first)
        } else if let string = value.stringValue {
            self.init(value: string, label: string)
        } else if let optionValue = value["value"]?.stringValue {
            self.init(
                value: optionValue,
                label: value["label"]?.stringValue ?? optionValue,
                description: value["description"]?.stringValue,
                isDisabled: value.flag("disabled")
            )
        } else {
            return nil
        }
    }

    /// The options as written: a list of them, or a mapping of values to labels, which the
    /// mapping's order cannot be kept for and is sorted by label.
    static func options(_ value: HADashboardValue?) -> [HADashboardSelectOption] {
        if let list = value?.arrayValue {
            return list.compactMap(HADashboardSelectOption.init)
        }
        if let mapping = value?.objectValue {
            return mapping.map { HADashboardSelectOption(value: $0.key, label: $0.value.stringValue ?? $0.key) }
                .sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
        }
        return []
    }
}
