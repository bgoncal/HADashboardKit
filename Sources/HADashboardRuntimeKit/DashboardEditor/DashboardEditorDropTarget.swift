/// Where something of a dashboard being edited can be dropped.
public enum DashboardEditorDropTarget: Equatable, Sendable {
    /// On another thing: it takes that one's place.
    case item(DashboardConfigPath)
    /// At the end of a list.
    case end(ofList: DashboardConfigPath)
    /// Where a view's sections are created: a card gets a section of its own, a section goes last.
    case newSection(view: DashboardConfigPath)
}
