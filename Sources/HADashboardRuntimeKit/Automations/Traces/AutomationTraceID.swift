import Foundation

/// What names one run of an automation or script (`TraceId`).
public struct AutomationTraceID: Hashable, Sendable {
    public let domain: AutomationsItemDomain
    /// The automation's `id`, or the script's object id.
    public let itemId: String
    public let runId: String

    public init(domain: AutomationsItemDomain, itemId: String, runId: String) {
        self.domain = domain
        self.itemId = itemId
        self.runId = runId
    }

    /// Reads `{"domain", "item_id", "run_id"}`. `nil` when one is missing.
    public init?(_ value: HADashboardValue?) {
        guard let value, let domain = value["domain"]?.stringValue, let itemId = value["item_id"]?.stringValue,
              let runId = value["run_id"]?.stringValue else {
            return nil
        }
        self.init(domain: AutomationsItemDomain(domain), itemId: itemId, runId: runId)
    }

    /// The page that shows the run: the frontend's `getTraceUrl`. `nil` for a domain that has no
    /// traces page.
    public var route: AutomationsRoute? {
        switch domain {
        case .automation: .automationTrace(id: itemId, runId: runId)
        case .script: .scriptTrace(id: itemId, runId: runId)
        case .unknown: nil
        }
    }
}
