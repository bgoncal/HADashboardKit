import HADashboardKit

/// Reading what was written for a card, a badge or a section, with everything it holds: keys nobody
/// here knows, and those whose value is null.
public enum DashboardEditorYAML {
    public static func result(
        of text: String,
        kind: DashboardItemKind
    ) -> Result<HADashboardValue, DashboardEditorYAMLProblem> {
        guard let value = try? HADashboardValue(preservingYAML: text) else {
            return .failure(.invalid)
        }
        // A badge may be nothing but its entity.
        if kind == .badge, value.stringValue?.isEmpty == false {
            return .success(value)
        }
        guard value.objectValue != nil else {
            return .failure(.invalid)
        }
        // A section without a type is a grid, and a badge without one shows its entity.
        if kind == .card, value["type"]?.stringValue?.isEmpty ?? true {
            return .failure(.missingType)
        }
        return .success(value)
    }
}
