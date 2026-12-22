import Foundation

/// The sidebar while it is customised (`dialog-edit-sidebar`): the panels that show, in their
/// order, then the hidden ones. The order and the hidden panels are what the frontend keeps for
/// the user under `sidebar` (`panelOrder`, `hiddenPanels`).
public struct SidebarEditor: Equatable, Sendable {
    /// The panels that show, in the order they show in.
    public private(set) var visible: [SidebarPanel]
    public private(set) var hidden: [SidebarPanel]
    private let startVisible: [String]
    private let startHidden: [String]

    /// The panels the sidebar never lists (`FIXED_PANELS`): they have their own place in it.
    public static let fixedPanels = ["profile", "config", "notfound"]
    /// The built-in panels that come before the other integrations', in this order
    /// (`SORT_VALUE_URL_PATHS`).
    public static let builtInOrder = ["energy", "map", "logbook", "history"]

    /// - Parameters:
    ///   - panels: the answer to `get_panels`.
    ///   - userData: what is kept for the user under `sidebar`.
    ///   - defaultPanel: the panel the user opens on (`getDefaultPanelUrlPath`).
    public init(panels: HADashboardValue?, userData: HADashboardValue?, defaultPanel: String) {
        let order = userData?["panelOrder"]?.arrayValue?.compactMap(\.stringValue) ?? []
        let hiddenByUser = userData?["hiddenPanels"]?.arrayValue?.compactMap(\.stringValue) ?? []
        let all = (panels?.objectValue ?? [:]).values.compactMap { panel -> (SidebarPanel, HADashboardValue)? in
            guard let urlPath = panel["url_path"]?.stringValue else {
                return nil
            }
            return (
                SidebarPanel(
                    urlPath: urlPath,
                    title: panel["title"]?.stringValue,
                    icon: panel["icon"]?.stringValue,
                    componentName: panel["component_name"]?.stringValue,
                    isDefault: urlPath == defaultPanel
                ),
                panel
            )
        }
        // `_computeHiddenPanels`: what the user hid, and what is hidden unless they placed it; the
        // default panel never is.
        var hiddenPaths = Set(hiddenByUser)
        for (panel, raw) in all where raw["default_visible"]?.boolValue == false
            && !order.contains(panel.urlPath) {
            hiddenPaths.insert(panel.urlPath)
        }
        hiddenPaths.remove(defaultPanel)

        // `computePanels`: the panels that show, the user's order first, then the frontend's own.
        let shown = all.filter { panel, raw in
            guard !Self.fixedPanels.contains(panel.urlPath) else {
                return false
            }
            if panel.isDefault {
                return true
            }
            return panel.title?.isEmpty == false && raw["show_in_sidebar"]?.boolValue != false
                && !hiddenPaths.contains(panel.urlPath)
        }
        .map(\.0)
        let reversed = Array(order.reversed())
        visible = shown.sorted { first, second in
            let firstIndex = reversed.firstIndex(of: first.urlPath) ?? -1
            let secondIndex = reversed.firstIndex(of: second.urlPath) ?? -1
            if firstIndex != secondIndex {
                return firstIndex > secondIndex
            }
            return Self.comesFirst(first, second)
        }
        hidden = all.map(\.0).filter { hiddenPaths.contains($0.urlPath) }
            .sorted { $0.urlPath < $1.urlPath }
        startVisible = visible.map(\.urlPath)
        startHidden = hidden.map(\.urlPath)
    }

    /// `defaultPanelSorter`: the default panel, the dashboards by title, the built-in panels in
    /// their order, then the rest by title.
    private static func comesFirst(_ first: SidebarPanel, _ second: SidebarPanel) -> Bool {
        if first.isDefault != second.isDefault {
            return first.isDefault
        }
        let byTitle = {
            (first.title ?? "").localizedStandardCompare(second.title ?? "") == .orderedAscending
        }
        let firstIsDashboard = first.componentName == "lovelace"
        let secondIsDashboard = second.componentName == "lovelace"
        if firstIsDashboard || secondIsDashboard {
            return firstIsDashboard && secondIsDashboard ? byTitle() : firstIsDashboard
        }
        let firstBuiltIn = builtInOrder.firstIndex(of: first.urlPath)
        let secondBuiltIn = builtInOrder.firstIndex(of: second.urlPath)
        switch (firstBuiltIn, secondBuiltIn) {
        case let (first?, second?): return first < second
        case (_?, nil): return true
        case (nil, _?): return false
        case (nil, nil): return byTitle()
        }
    }

    /// Moves panels that show, as a list's drag does.
    public mutating func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        let moved = source.map { visible[$0] }
        var remaining = visible.enumerated().filter { !source.contains($0.offset) }.map(\.element)
        let before = source.filter { $0 < destination }.count
        remaining.insert(contentsOf: moved, at: min(max(destination - before, 0), remaining.count))
        visible = remaining
    }

    /// Hides a panel that shows, or shows a hidden one at the end. The default panel cannot be
    /// hidden.
    public mutating func toggle(_ panel: SidebarPanel) {
        if let index = hidden.firstIndex(of: panel) {
            hidden.remove(at: index)
            visible.append(panel)
        } else if let index = visible.firstIndex(of: panel), !panel.isDefault {
            visible.remove(at: index)
            hidden.append(panel)
        }
    }

    /// The order to keep: every panel that shows.
    public var order: [String] {
        visible.map(\.urlPath)
    }

    public var hiddenPanels: [String] {
        hidden.map(\.urlPath)
    }

    /// Whether anything changed since the editor opened.
    public var isDirty: Bool {
        order != startVisible || hiddenPanels != startHidden
    }

    /// What `frontend/set_user_data` keeps under `sidebar`.
    public var userData: HADashboardValue {
        [
            "panelOrder": .array(order.map(HADashboardValue.string)),
            "hiddenPanels": .array(hiddenPanels.map(HADashboardValue.string)),
        ]
    }

    /// What "Reset to defaults" keeps: nothing.
    public static let resetUserData: HADashboardValue = .object([:])

    /// The panel the user opens on (`getDefaultPanelUrlPath`): their own choice, everyone's, or
    /// the overview; the old overview only where one is still configured.
    public static func defaultPanel(
        userCore: HADashboardValue?,
        systemCore: HADashboardValue?,
        panels: HADashboardValue?
    ) -> String {
        let chosen = [userCore, systemCore].compactMap { $0?["default_panel"]?.stringValue }.first { !$0.isEmpty }
            ?? ManagedDashboard.defaultPanel
        if chosen == "lovelace", panels?["lovelace"]?["config"]?.objectValue == nil {
            return ManagedDashboard.defaultPanel
        }
        return chosen
    }
}
