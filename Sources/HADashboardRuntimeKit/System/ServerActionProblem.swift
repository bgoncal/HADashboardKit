import Foundation

/// Why the actions tool does not ask the server to perform what is written (`tools-action`'s
/// `errors`).
public enum ServerActionProblem: Equatable, Sendable {
    /// The YAML does not read, or is not a mapping.
    case invalidYAML
    case noAction
    /// The action is not in the form `domain.action`.
    case invalidAction
    case noTarget
    /// The key of the first required field without a value.
    case missingField(String)
}
