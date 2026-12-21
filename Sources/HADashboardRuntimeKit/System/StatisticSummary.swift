import Foundation

/// A statistic the recorder keeps, as the developer tools' statistics list it: its id, name, unit
/// and source, and what is wrong with it (`recorder/list_statistic_ids` with
/// `recorder/validate_statistics`).
public struct StatisticSummary: Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String?
    public var unit: String?
    /// `recorder` for an entity's statistics, an integration's domain for imported ones.
    public var source: String?
    /// What is wrong with it, by the issue's type (`units_changed`, `no_state`…).
    public var issues: [String]

    public init(id: String, name: String? = nil, unit: String? = nil, source: String? = nil, issues: [String] = []) {
        self.id = id
        self.name = name
        self.unit = unit
        self.source = source
        self.issues = issues
    }

    /// The statistics of a `recorder/list_statistic_ids` answer with the issues of a
    /// `recorder/validate_statistics` one, the ones with issues first, then by id
    /// (`tools-statistics`' sort).
    public static func statistics(ids: HADashboardValue?, issues: HADashboardValue?) -> [StatisticSummary] {
        let issuesById = (issues?.objectValue ?? [:]).mapValues { list in
            (list.arrayValue ?? []).compactMap { $0["type"]?.stringValue }
        }
        var statistics = (ids?.arrayValue ?? []).compactMap { value -> StatisticSummary? in
            guard let id = value["statistic_id"]?.stringValue else {
                return nil
            }
            return StatisticSummary(
                id: id,
                name: value["name"]?.stringValue,
                unit: value["statistics_unit_of_measurement"]?.stringValue,
                source: value["source"]?.stringValue,
                issues: issuesById[id] ?? []
            )
        }
        // An issue can be about a statistic the recorder no longer lists.
        let listed = Set(statistics.map(\.id))
        for (id, types) in issuesById where !listed.contains(id) && !types.isEmpty {
            statistics.append(StatisticSummary(id: id, issues: types))
        }
        return statistics.sorted { ($0.issues.isEmpty ? 1 : 0, $0.id) < ($1.issues.isEmpty ? 1 : 0, $1.id) }
    }
}
