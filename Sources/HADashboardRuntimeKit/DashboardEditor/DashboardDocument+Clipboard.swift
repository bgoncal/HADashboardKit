import HADashboardKit

/// Pasting (`src/panels/lovelace/editor/clipboard-actions.ts`, `performPaste`).
public extension DashboardDocument {
    /// Puts what was copied after the thing at the address, or in its place.
    ///
    /// - Parameters:
    ///   - replacing: A panel view has room for one card, so pasting there replaces it.
    ///   - adoptingLayout: A card pasted beside one of the sidebar's goes to the sidebar too.
    func pasting(
        _ value: HADashboardValue,
        at path: DashboardConfigPath,
        replacing: Bool = false,
        adoptingLayout: Bool = false
    ) throws -> DashboardDocument {
        var pasted = value
        if adoptingLayout, let target = try self.value(at: path) {
            pasted = Self.adoptingViewLayout(of: target, card: value)
        }
        guard !replacing, let index = path.index else {
            return try setting(pasted, at: path)
        }
        return try inserting(pasted, at: path.parent.appending(.index(index + 1)))
    }
}
