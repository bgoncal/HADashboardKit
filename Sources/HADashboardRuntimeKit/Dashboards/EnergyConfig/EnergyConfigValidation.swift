import Foundation

/// What is wrong with the energy configuration (`EnergyPreferencesValidation`): for each list, the
/// issues of each of its items, in the list's order.
public struct EnergyConfigValidation: Equatable, Sendable {
    private let issues: [String: [[EnergyConfigIssue]]]

    public init(issues: [String: [[EnergyConfigIssue]]] = [:]) {
        self.issues = issues
    }

    /// Reads the answer to `energy/validate`.
    public init(value: HADashboardValue?) {
        var issues: [String: [[EnergyConfigIssue]]] = [:]
        for (section, items) in value?.objectValue ?? [:] {
            issues[section] = (items.arrayValue ?? []).map { item in
                (item.arrayValue ?? []).compactMap(EnergyConfigIssue.init(value:))
            }
        }
        self.init(issues: issues)
    }

    /// What is wrong with an item.
    public func issues(of item: EnergyConfigItem) -> [EnergyConfigIssue] {
        let section = issues[item.group.section.rawValue] ?? []
        return section.indices.contains(item.index) ? section[item.index] : []
    }

    public var isEmpty: Bool {
        issues.values.allSatisfy { $0.allSatisfy(\.isEmpty) }
    }
}
