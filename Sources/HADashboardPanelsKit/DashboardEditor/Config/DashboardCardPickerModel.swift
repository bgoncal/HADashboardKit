import Combine
import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Where the card picker is: what is searched, which parts of the home are open and which entity
/// cards are suggested for.
@MainActor
final class DashboardCardPickerModel: ObservableObject {
    @Published var tab: String? = DashboardCardPickerTab.entity.rawValue
    @Published var entitySearch = ""
    @Published var cardSearch = ""
    @Published var entityId: String?
    @Published private(set) var expanded: Set<String>

    let tree: DashboardEntityTree
    let catalog: DashboardCardCatalog
    private let context: DashboardContext
    private let stubs: DashboardCardStubs
    /// What a new card of each kind starts as, looked for once.
    private var made: [DashboardCardType: HADashboardValue] = [:]

    init(context: DashboardContext, dashboard: HADashboardValue) {
        let tree = DashboardEntityTree(context: context)
        self.context = context
        self.tree = tree
        catalog = DashboardCardCatalog(words: context.strings.form.words)
        stubs = DashboardCardStubs(context: context, dashboard: dashboard)
        expanded = tree.initiallyExpanded
    }

    var shownTab: DashboardCardPickerTab {
        tab.flatMap(DashboardCardPickerTab.init) ?? .entity
    }

    /// The search of the tab that is open; there is one field for both.
    var search: String {
        get { shownTab == .entity ? entitySearch : cardSearch }
        set {
            if shownTab == .entity {
                entitySearch = newValue
            } else {
                cardSearch = newValue
            }
        }
    }

    func isExpanded(_ id: String) -> Bool {
        expanded.contains(id)
    }

    func toggle(_ id: String) {
        expanded.formSymmetricDifference([id])
    }

    func stub(_ type: DashboardCardType) -> HADashboardValue {
        if let stub = made[type] {
            return stub
        }
        let stub = HADashboardValue.object(stubs.card(type))
        made[type] = stub
        return stub
    }

    var suggestions: [DashboardCardSuggestion] {
        entityId.map { DashboardCardSuggestions(context: context).cards(for: $0) } ?? []
    }

    /// The tree as rows: a branch's own only while it is open.
    func rows(_ nodes: [DashboardEntityTree.Node], depth: Int = 0) -> [DashboardCardPickerRow] {
        nodes.flatMap { node in
            [DashboardCardPickerRow(node: node, depth: depth)]
                + (expanded.contains(node.id) ? rows(node.children, depth: depth + 1) : [])
        }
    }
}
