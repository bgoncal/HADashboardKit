import Foundation

/// Where the frontend's automation editor is once it moved by itself, by the address its web view
/// has: still on an automation, or away from it.
public enum AutomationWebEditorLocation: Equatable, Sendable {
    /// On an automation's own pages: its editor, its read-only page or its traces.
    case automation(AutomationsRoute)
    /// On the list of automations, where the editor's back button and its delete lead.
    case list
    /// On any other page of the frontend.
    case elsewhere(path: String)
    /// On no page yet: the root the frontend starts from, or its sign-in.
    case starting

    public init(path: String) {
        let parts = path.split(separator: "?").first.map { $0.split(separator: "/").map(String.init) } ?? []
        if parts.isEmpty || parts.first == "auth" {
            self = .starting
            return
        }
        switch AutomationsRoute(address: path) {
        case let route? where route.isOfAutomation:
            self = .automation(route)
        default:
            let isList = parts == ["config", "automation"] || parts == ["config", "automation", "dashboard"]
            self = isList ? .list : .elsewhere(path: path)
        }
    }
}

private extension AutomationsRoute {
    var isOfAutomation: Bool {
        switch self {
        case .automationEditor, .automationShow, .automationTrace:
            true
        case .scriptEditor, .scriptShow, .scriptTrace, .sceneEditor, .blueprints, .blueprintImport, .blueprintEditor:
            false
        }
    }
}
