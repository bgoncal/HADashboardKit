import Foundation

/// Which flow handlers the server lists: those of integrations or of helpers, the `type` of
/// `config_entries/flow_handlers`.
public enum ConfigFlowHandlerType: String, CaseIterable, Sendable {
    case integration
    case helper
}
