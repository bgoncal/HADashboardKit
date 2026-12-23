/// What the menu of a card, a badge or a section offers (`hui-card-edit-mode`, `hui-card-options`,
/// `hui-badge-edit-mode`, `hui-section-edit-mode`).
///
/// Moving by a step is in every list's menu, where the frontend has it only in the views that cannot be
/// dragged in: dragging is out of reach for whoever uses VoiceOver or a switch.
public enum DashboardEditMenu {
    /// - Parameters:
    ///   - index: its place in its list, `nil` for the only card of a header or a footer.
    ///   - count: how many things the list has.
    ///   - canPaste: whether a thing of its kind was copied.
    public static func card(
        in place: DashboardEditPlace,
        index: Int?,
        count: Int,
        canPaste: Bool
    ) -> [DashboardEditAction] {
        switch place {
        case .header, .footer:
            [.edit, .copy, .cut, .delete]
        case .imported:
            // `noEdit` and `noDuplicate`: it is there to be moved to a section, or deleted.
            [.moveToView, .copy, .cut, .delete]
        case .panel:
            [.edit, .moveToView, .duplicate, .copy, .cut] + paste(canPaste) + [.delete]
        case .section, .column:
            [.edit, .moveToView] + steps(index: index, count: count) + [.duplicate, .copy, .cut]
                + paste(canPaste) + [.delete]
        case .sidebarView:
            [.edit, .moveToView] + steps(index: index, count: count) + [.changeColumn, .duplicate, .copy, .cut]
                + paste(canPaste) + [.delete]
        }
    }

    public static func badge(index: Int, count: Int) -> [DashboardEditAction] {
        [.edit] + steps(index: index, count: count).filter { $0 != .changePosition } + [
            .duplicate,
            .copy,
            .cut,
            .delete,
        ]
    }

    /// - Parameter isAutomatic: whether a strategy writes the section.
    public static func section(
        index: Int,
        count: Int,
        canPaste: Bool,
        isAutomatic: Bool = false
    ) -> [DashboardEditAction] {
        [.edit, .moveToView] + steps(index: index, count: count).filter { $0 != .changePosition }
            + (isAutomatic ? [.convertToManual] : []) + [.duplicate, .copy, .cut] + paste(canPaste) + [.delete]
    }

    private static func steps(index: Int?, count: Int) -> [DashboardEditAction] {
        guard let index, count > 1 else {
            return []
        }
        return (index > 0 ? [.moveBack] : []) + (index < count - 1 ? [.moveForward] : []) + [.changePosition]
    }

    private static func paste(_ canPaste: Bool) -> [DashboardEditAction] {
        canPaste ? [.paste] : []
    }
}
