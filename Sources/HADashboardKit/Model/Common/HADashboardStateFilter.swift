import Foundation

/// One of the states an `entity-filter` lets through, as it was written before conditions: the
/// frontend's `LegacyStateFilter`. A bare value is "the state is this".
public struct HADashboardStateFilter: Equatable, Sendable {
    /// The comparison: `==`, `!=`, `<`, `>`, `in`, `not in`, `regex`… `nil` is `==`.
    public let comparison: String?
    /// The attribute compared, in place of the state.
    public let attribute: String?
    /// What it is compared with. Several for `in` and `not in`.
    public let values: [String]

    init?(value: HADashboardValue) {
        if let single = value.stringValue {
            self.comparison = nil
            self.attribute = nil
            self.values = [single]
            return
        }
        guard value.objectValue != nil else {
            return nil
        }
        self.comparison = value["operator"]?.stringValue
        self.attribute = value["attribute"]?.stringValue
        self.values = value["value"]?.stringArrayValue ?? []
    }

    static func list(from value: HADashboardValue?) -> [HADashboardStateFilter]? {
        value?.arrayValue?.compactMap(HADashboardStateFilter.init(value:))
    }
}
