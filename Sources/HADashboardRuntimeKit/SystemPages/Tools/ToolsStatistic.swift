import Foundation

/// A statistic as the developer tools' statistics list it (`StatisticsMetaData` with its issues):
/// what `recorder/list_statistic_ids` says of it and what `recorder/validate_statistics` finds
/// wrong with it.
public struct ToolsStatistic: Identifiable, Equatable, Sendable {
    public var id: String
    /// The name the recorder keeps, for a statistic that is no entity's.
    public var name: String?
    /// `statistics_unit_of_measurement`
    public var unit: String?
    /// `recorder` for an entity's statistics, an integration's domain for imported ones.
    public var source: String
    /// Whether it has a sum, which can be adjusted.
    public var hasSum: Bool
    public var meanType: StatisticMeanType
    public var unitClass: String?
    public var issues: [StatisticIssue]

    public init(
        id: String,
        name: String? = nil,
        unit: String? = nil,
        source: String = "",
        hasSum: Bool = false,
        meanType: StatisticMeanType = .none,
        unitClass: String? = nil,
        issues: [StatisticIssue] = []
    ) {
        self.id = id
        self.name = name
        self.unit = unit
        self.source = source
        self.hasSum = hasSum
        self.meanType = meanType
        self.unitClass = unitClass
        self.issues = issues
    }

    /// The issue the Fix button opens: the first by ``StatisticIssueType/fixOrder``.
    public var issueToFix: StatisticIssue? {
        issues.enumerated().min { ($0.element.type.fixOrder, $0.offset) < ($1.element.type.fixOrder, $1.offset) }?
            .element
    }

    /// Whether any of its issues can be fixed, which names the button Fix issue rather than Info.
    public var hasFixableIssue: Bool {
        issues.contains { $0.type.isFixable }
    }

    /// Whether it is an entity's statistic or one an integration imported (`isExternalStatistic`:
    /// its id has a colon).
    public var isExternal: Bool {
        id.contains(":")
    }

    /// The statistics of a `recorder/list_statistic_ids` answer with the issues of a
    /// `recorder/validate_statistics` one, as `tools-statistics` puts them together: an issue
    /// about a statistic the recorder no longer lists adds a row for it. The ones with issues
    /// come first, then by id.
    public static func statistics(ids: HADashboardValue?, issues: HADashboardValue?) -> [ToolsStatistic] {
        var issuesById: [String: [StatisticIssue]] = [:]
        for (id, list) in issues?.objectValue ?? [:] {
            let found = (list.arrayValue ?? []).compactMap { StatisticIssue(value: $0, statisticId: id) }
            if !found.isEmpty {
                issuesById[id] = found
            }
        }
        var statistics = (ids?.arrayValue ?? []).compactMap { value -> ToolsStatistic? in
            guard let id = value["statistic_id"]?.stringValue else {
                return nil
            }
            return ToolsStatistic(
                id: id,
                name: value["name"]?.stringValue,
                unit: value["statistics_unit_of_measurement"]?.stringValue,
                source: value["source"]?.stringValue ?? "",
                hasSum: value["has_sum"]?.boolValue ?? false,
                meanType: StatisticMeanType(value: value["mean_type"]),
                unitClass: value["unit_class"]?.stringValue,
                issues: issuesById[id] ?? []
            )
        }
        let listed = Set(statistics.map(\.id))
        for (id, found) in issuesById where !listed.contains(id) {
            statistics.append(ToolsStatistic(id: id, issues: found))
        }
        return statistics.sorted { ($0.issues.isEmpty ? 1 : 0, $0.id) < ($1.issues.isEmpty ? 1 : 0, $1.id) }
    }
}
