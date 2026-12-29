import Foundation

/// The kinds of data entry flow the server runs: the frontend's `FlowType`, as a step's
/// `next_flow` names them.
public enum DataEntryFlowType: String, CaseIterable, Sendable {
    /// Sets up an integration: `config_flow`.
    case configFlow = "config_flow"
    /// Sets up a part of an integration's entry: `config_subentries_flow`.
    case configSubentriesFlow = "config_subentries_flow"
    /// Changes an entry's options: `options_flow`.
    case optionsFlow = "options_flow"
    /// Repairs an issue: `repair_flow`.
    case repairFlow = "repair_flow"
    case unknown

    /// Where the server takes the flow's steps (`/api/<path>`): `config/config_entries/flow`,
    /// `config/config_entries/options/flow`, `repairs/issues/fix`. `nil` for a kind no screen runs.
    public var path: String? {
        switch self {
        case .configFlow: "config/config_entries/flow"
        case .optionsFlow: "config/config_entries/options/flow"
        case .repairFlow: "repairs/issues/fix"
        case .configSubentriesFlow: "config/config_entries/subentries/flow"
        case .unknown: nil
        }
    }

    /// The category of the server's translations the flow's words are in.
    public var translationCategory: FrontendTranslationCategory {
        switch self {
        case .configFlow, .unknown: .config
        case .configSubentriesFlow: .configSubentries
        case .optionsFlow: .options
        case .repairFlow: .issues
        }
    }
}
