import Foundation

/// What a link to the states tool says to show (`toolsStateViewFromUrl`): the search, the
/// attribute filter, the entity that is open and whether its state is being set. The frontend's
/// table filters, sorting and widths have no counterpart here and are kept in the query untouched.
public struct ToolsStateLink: Equatable, Sendable {
    /// `search`: what the search field holds.
    public var search: String
    /// `attribute`: the attribute filter's text.
    public var attribute: String
    /// `open`: the entity whose details are open.
    public var open: String?
    /// `view`: what is shown of the open entity. Only read with `open`.
    public var view: ToolsStateSidebarView

    public init(
        search: String = "",
        attribute: String = "",
        open: String? = nil,
        view: ToolsStateSidebarView = .details
    ) {
        self.search = search
        self.attribute = attribute
        self.open = open
        self.view = view
    }

    public init(query: SystemPagesQuery) {
        self.search = query["search"] ?? ""
        self.attribute = query["attribute"] ?? ""
        self.open = query["open"].flatMap { $0.isEmpty ? nil : $0 }
        let view = query["view"].map(ToolsStateSidebarView.init(rawValue:)) ?? .details
        self.view = open != nil && view == .setState ? .setState : .details
    }

    /// The link written back, as `toolsStateParamsFromView` writes it.
    public var query: SystemPagesQuery {
        var query = SystemPagesQuery()
        query.append("search", search)
        query.append("attribute", attribute)
        query.append("open", open)
        if open != nil, view == .setState {
            query.append("view", ToolsStateSidebarView.setState.rawValue)
        }
        return query
    }
}
