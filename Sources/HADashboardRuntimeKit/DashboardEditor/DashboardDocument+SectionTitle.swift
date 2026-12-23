import HADashboardKit

/// The title a section may still have, from before sections had heading cards: it is drawn as one, so
/// it is edited as one.
public extension DashboardDocument {
    /// Where the title of a section is.
    static func titlePath(ofSection section: DashboardConfigPath) -> DashboardConfigPath {
        section.appending("title")
    }

    /// The dashboard and the address an edit is done on. For the title of a section that is the heading
    /// card it is drawn as, which is written in its place; for anything else, what was given.
    func editable(
        at path: DashboardConfigPath
    ) throws -> (document: DashboardDocument, path: DashboardConfigPath) {
        guard path.segments.last == "title", path.parent.itemKind == .section else {
            return (self, path)
        }
        return try (migratingSectionTitle(at: path.parent), path.parent.appending(["cards", 0]))
    }
}
