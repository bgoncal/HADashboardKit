import Foundation
import HADashboardKit
import HAKit

/// The forms of a condition: a dashboard's own words for one and the automations' words, which its
/// editor asks for. A configuration keeps the words it has until it is edited.
public enum DashboardConditionConversion {
    /// What the editor of a condition is told by one that picks entities, whose conditions name none.
    public static let filterKey = "condition_filter"

    /// What is kept of a row whatever its condition says (`CONDITION_ROW_CONFIG_KEYS`).
    private static let rowKeys = ["alias", "enabled", "note"]

    /// A dashboard's `state` and `numeric_state` as an automation writes them
    /// (`toCoreEditorCondition`); every other condition as it is.
    ///
    /// - Parameter entityId: The entity meant when the condition names none.
    static func core(_ condition: [String: HADashboardValue], entityId: String?) -> [String: HADashboardValue] {
        guard condition["entity_id"] == nil else {
            return condition
        }
        let own = condition["entity"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        let entity = HADashboardValue.string(own ?? entityId ?? "")
        switch DashboardConditionType(.object(condition)) {
        case .state:
            var state = condition
            state["entity"] = nil
            state["condition"] = "state"
            state["entity_id"] = entity
            guard state["state"] == nil, let not = state["state_not"] else {
                state["state_not"] = nil
                state["state"] = condition["state"] ?? []
                return state
            }
            // An automation has no `state_not`: it is a `not` around the state.
            state["state_not"] = nil
            state["state"] = not
            var container: [String: HADashboardValue] = ["condition": "not"]
            for key in rowKeys {
                container[key] = state.removeValue(forKey: key)
            }
            container["conditions"] = [.object(state)]
            return container
        case .numericState:
            var numeric = condition
            numeric["entity"] = nil
            numeric["entity_id"] = entity
            return numeric
        default:
            return condition
        }
    }

    /// A location condition that names its zones by what a person's state says, as one that names the
    /// zones themselves and holds in the same places (`migrateLocationCondition`).
    ///
    /// - Parameters:
    ///   - zones: The home's zones, with what each is called.
    ///   - taken: The ids no zone can have any more.
    static func location(
        _ condition: [String: HADashboardValue],
        zones: [(id: String, name: String)],
        taken: Set<String>
    ) -> [String: HADashboardValue] {
        guard let names = condition["locations"]?.stringArrayValue else {
            return condition
        }
        var ids: [String] = []
        var missing: Set<String> = []
        var isAway = condition["away"]?.boolValue == true
        for name in names {
            switch name {
            case "not_home": isAway = true
            case "home": ids.append("zone.home")
            default:
                let known = zones.filter { $0.name == name && $0.id != "zone.home" }.map(\.id)
                if known.isEmpty {
                    let id = missingZone(name, taken: taken.union(missing))
                    missing.insert(id)
                    ids.append(id)
                } else {
                    ids += known
                }
            }
        }
        var seen: Set<String> = []
        ids = ids.filter { seen.insert($0).inserted }
        var migrated = condition
        migrated["locations"] = nil
        migrated["target"] = ids.isEmpty ? [:] : ["entity_id": .array(ids.map(HADashboardValue.string))]
        migrated["match_mode"] = "active_zone"
        migrated["away"] = isAway ? true : nil
        return migrated
    }

    /// The id of a zone nobody has, for a name that is nobody's.
    private static func missingZone(_ name: String, taken: Set<String>) -> String {
        let plain = name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
        let slug = plain.map { $0.isASCII && ($0.isLetter || $0.isNumber) ? $0 : "_" }
        let base = "zone." + String(slug).split(separator: "_").joined(separator: "_")
        var id = base
        var number = 2
        while taken.contains(id) {
            id = "\(base)_\(number)"
            number += 1
        }
        return id
    }

    /// Whether a condition can pick entities (`isFilterCompatibleCondition`): one the dashboard checks
    /// itself, and that names no entity.
    public static func canFilter(_ condition: HADashboardValue) -> Bool {
        let type = DashboardConditionType(condition)
        if type.isContainer {
            guard let conditions = condition["conditions"] else {
                return true
            }
            return conditions.arrayValue?.allSatisfy(canFilter) ?? false
        }
        return condition["entity_id"] == nil && condition["entity"]?.stringValue?.isEmpty != false
            && !type.isCheckedByServer && type != .unknown
    }
}
