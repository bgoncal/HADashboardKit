import Foundation

/// What a data entry flow is opened on: an integration to set up, a discovered device's flow to go
/// on with, an entry's options, an issue to repair, or a flow another one handed over to.
public enum DataEntryFlowStart: Hashable, Sendable {
    /// Sets up an integration: `POST config/config_entries/flow` with its domain.
    case config(handler: String)
    /// Goes on with a flow the server already runs, as a discovered device's.
    case resume(type: DataEntryFlowType, flowId: String, handler: String)
    /// Changes an entry's options: `POST config/config_entries/options/flow` with its id.
    case options(entryId: String, domain: String)
    /// Repairs an issue: `POST repairs/issues/fix`.
    case repair(domain: String, issueId: String, translationKey: String?, placeholders: [String: String])

    public var type: DataEntryFlowType {
        switch self {
        case .config: .configFlow
        case let .resume(type, _, _): type
        case .options: .optionsFlow
        case .repair: .repairFlow
        }
    }

    /// The integration the flow is for, whose words it is said in.
    public var domain: String {
        switch self {
        case let .config(handler): handler
        case let .resume(_, _, handler): handler
        case let .options(_, domain): domain
        case let .repair(domain, _, _, _): domain
        }
    }

    /// What the server is asked first: to start the flow, or for the step a running one is on.
    public var firstRequest: DataEntryFlowServerRequest {
        switch self {
        case let .config(handler):
            .create(type: .configFlow, body: ["handler": .string(handler)])
        case let .resume(type, flowId, _):
            .fetch(type: type, flowId: flowId)
        case let .options(entryId, _):
            .create(type: .optionsFlow, body: ["handler": .string(entryId)])
        case let .repair(domain, issueId, _, _):
            .create(type: .repairFlow, body: ["handler": .string(domain), "issue_id": .string(issueId)])
        }
    }

    /// An issue to repair, as the repairs page has it.
    public static func repair(_ issue: RepairsIssue) -> DataEntryFlowStart {
        .repair(
            domain: issue.domain,
            issueId: issue.issueId,
            translationKey: issue.translationKey,
            placeholders: issue.translationPlaceholders
        )
    }
}
