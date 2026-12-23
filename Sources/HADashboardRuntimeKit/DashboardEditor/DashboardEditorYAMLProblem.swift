/// Why what was written for a card, a badge or a section cannot be used.
public enum DashboardEditorYAMLProblem: Error, Equatable, Sendable {
    /// It cannot be read, or is no configuration.
    case invalid
    /// It is a card that does not say which.
    case missingType
}
