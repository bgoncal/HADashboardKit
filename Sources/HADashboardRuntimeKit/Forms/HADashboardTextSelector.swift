import Foundation

/// The options of a text selector. The frontend's `StringSelector`.
public struct HADashboardTextSelector: Equatable, Sendable {
    public let isMultiline: Bool
    public let type: HADashboardTextSelectorType?
    public let prefix: String?
    public let suffix: String?
    public let placeholder: String?
    public let autocomplete: String?
    /// Takes several texts, as a list.
    public let isMultiple: Bool
    /// A regular expression every text has to match.
    public let pattern: String?

    public init(
        isMultiline: Bool = false,
        type: HADashboardTextSelectorType? = nil,
        prefix: String? = nil,
        suffix: String? = nil,
        placeholder: String? = nil,
        autocomplete: String? = nil,
        isMultiple: Bool = false,
        pattern: String? = nil
    ) {
        self.isMultiline = isMultiline
        self.type = type
        self.prefix = prefix
        self.suffix = suffix
        self.placeholder = placeholder
        self.autocomplete = autocomplete
        self.isMultiple = isMultiple
        self.pattern = pattern
    }

    init(_ value: HADashboardValue) {
        self.init(
            isMultiline: value.flag("multiline"),
            type: value["type"]?.stringValue.map { HADashboardTextSelectorType(rawValue: $0) ?? .unknown },
            prefix: value["prefix"]?.stringValue,
            suffix: value["suffix"]?.stringValue,
            placeholder: value["placeholder"]?.stringValue,
            autocomplete: value["autocomplete"]?.stringValue,
            isMultiple: value.flag("multiple"),
            pattern: value["pattern"]?.stringValue
        )
    }
}
