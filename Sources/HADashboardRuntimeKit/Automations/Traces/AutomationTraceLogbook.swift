import Foundation

/// What the logbook says a run did (`getLogbookDataForContext`, `ha-trace-logbook` and the
/// logbook tab of `ha-trace-path-details`).
///
/// The frontend asks the server for the entries of the run's context. Here the entries of the
/// stretch the run took are read, and those of the run are told from the others: the entry of the
/// run itself by its context or run id, the others by the automation or script that caused them.
public enum AutomationTraceLogbook {
    /// The stretch to read the logbook over for a run: from its start to a little after its end,
    /// or to now while it runs.
    public static func interval(of run: AutomationTraceSummary, now: Date = Date()) -> DateInterval {
        let end = run.finish?.addingTimeInterval(1) ?? now
        return DateInterval(start: run.start, end: max(end, run.start))
    }

    /// The entries of a run among those of its stretch, oldest first.
    ///
    /// - Parameter entityId: the automation's or script's entity, when the home has it.
    public static func entries(
        of trace: AutomationTrace,
        entityId: String?,
        in entries: [HADashboardValue]
    ) -> [HADashboardValue] {
        entries
            .filter { entry in
                if let contextId = trace.contextId, entry["context_id"]?.stringValue == contextId {
                    return true
                }
                if entry["run_id"]?.stringValue == trace.summary.runId {
                    return true
                }
                guard let entityId else {
                    return false
                }
                // What the run caused names the automation or script as its cause; the run's own
                // entry of another run is not this one's.
                return entry["context_entity_id"]?.stringValue == entityId
                    && entry["context_id"] == nil && entry["run_id"] == nil
            }
            .sorted { ($0["when"]?.doubleValue ?? 0) < ($1["when"]?.doubleValue ?? 0) }
    }

    /// The entries between a step and the next: what the logbook tab of a step's details lists.
    /// `nil` for a step that did not run.
    public static func entries(
        of trace: AutomationTrace,
        at path: String,
        in entries: [HADashboardValue]
    ) -> [HADashboardValue]? {
        let tracked = trace.nodePaths
        guard let index = tracked.firstIndex(of: path), let start = trace.steps(at: path).first?.timestamp else {
            return nil
        }
        let date: (HADashboardValue) -> Date = { Date(timeIntervalSince1970: $0["when"]?.doubleValue ?? 0) }
        let next = index < tracked.count - 1 ? trace.steps(at: tracked[index + 1]).first?.timestamp : nil
        guard let end = next else {
            // The last step: everything from it on.
            return Array(entries.drop { date($0) < start })
        }
        var found: [HADashboardValue] = []
        for entry in entries where date(entry) >= start {
            if date(entry) < end {
                found.append(entry)
            } else {
                break
            }
        }
        return found
    }
}
