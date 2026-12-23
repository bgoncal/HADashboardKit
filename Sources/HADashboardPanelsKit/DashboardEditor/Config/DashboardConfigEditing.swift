import Combine
import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The card or badge a dialog edits, shared by the pages the dialog opens for its parts: a row, a
/// feature, a card inside a stack. Each of them writes into the same configuration, so that the
/// preview of every page is the whole card, and nothing is saved before the dialog is.
@MainActor
final class DashboardConfigEditing: ObservableObject {
    @Published var root: HADashboardValue
    /// Whether the YAML of the open page cannot be read, so that there is nothing to save.
    @Published var hasProblem = false
    /// Whether it is a card or a badge.
    let kind: DashboardConfigFormKind
    /// Where the card is, when that is in a section of a grid.
    let grid: DashboardConfigGridPlace?
    /// The whole dashboard: a new card starts with an entity it does not show yet.
    let dashboard: HADashboardValue
    let strings: DashboardEditorStrings
    let clipboard: DashboardClipboard
    let services: DashboardConfigServices

    init(
        root: HADashboardValue,
        kind: DashboardConfigFormKind = .card,
        grid: DashboardConfigGridPlace? = nil,
        dashboard: HADashboardValue = .null,
        strings: DashboardEditorStrings,
        clipboard: DashboardClipboard,
        services: DashboardConfigServices
    ) {
        self.root = root
        self.kind = kind
        self.grid = grid
        self.dashboard = dashboard
        self.strings = strings
        self.clipboard = clipboard
        self.services = services
    }

    /// Where the words of the dialog are: a card's and a badge's have the same names.
    var wordBase: String {
        kind == .badge ? "edit_badge" : "edit_card"
    }
}
