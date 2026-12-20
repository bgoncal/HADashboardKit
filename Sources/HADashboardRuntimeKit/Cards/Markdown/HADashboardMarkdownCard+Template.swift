import Foundation

public extension HADashboardMarkdownCard {
    /// The only template filled in without the server: what the home dashboard greets the user
    /// with.
    private static let userTemplate = "{{ user }}"
    /// What opens an expression, a statement or a comment of a Jinja template.
    private static let templateDelimiters = ["{{", "{%", "{#"]

    /// Whether the content is a template the server has to render, rather than text that renders
    /// to itself.
    var hasTemplate: Bool {
        Self.templateDelimiters.contains { content.contains($0) }
    }

    /// What the frontend's `hui-markdown-card` subscribes with: the content as a template, with
    /// the card's configuration and the user's name to read, strictly.
    ///
    /// - Parameters:
    ///   - config: the card's whole configuration, as written (`HADashboardCard.raw`).
    ///   - userName: the name of the user the dashboard is shown to.
    func templateRequest(config: HADashboardValue, userName: String?) -> DashboardTemplateRequest {
        DashboardTemplateRequest(
            template: content,
            variables: [
                Variable.config.rawValue: config,
                Variable.user.rawValue: .string(userName ?? ""),
            ],
            // The frontend sends the `entity_id` its documentation names, not the `entity_ids` of
            // its type.
            entityIds: config[Variable.entityId.rawValue],
            strict: true,
            // Only the card's editor asks for errors, and a native dashboard has none.
            reportsErrors: false
        )
    }

    /// What is shown when the server cannot render the content: the content as written, with the
    /// user's name filled in.
    func unrenderedContent(userName: String?) -> String {
        content.replacingOccurrences(of: Self.userTemplate, with: userName ?? "")
    }

    /// What is shown while the server has not rendered the content yet: nothing where it is a
    /// template, as in the frontend, so that it is never seen as written; the text itself where it
    /// renders to itself.
    func pendingContent(userName: String?) -> String {
        hasTemplate ? "" : unrenderedContent(userName: userName)
    }

    /// Whether the card is left out for what its content rendered to: `show_empty: false` and
    /// nothing rendered.
    func isHidden(rendered: String?) -> Bool {
        showsEmpty == false && rendered?.isEmpty == true
    }

    /// The names the template reads its variables and the card's entities under.
    private enum Variable: String {
        case config
        case user
        case entityId = "entity_id"
    }
}
