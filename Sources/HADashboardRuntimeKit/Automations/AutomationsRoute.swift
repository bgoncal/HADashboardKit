import Foundation

/// The pages of the automation, script, scene and blueprint sections of the server's settings
/// that are not their lists, by the address the frontend gives each
/// (`ha-config-automation.ts`, `ha-config-script.ts`, `ha-config-scene.ts`, `ha-config-blueprint.ts`)
/// with the query the page reads.
public enum AutomationsRoute: Equatable, Sendable {
    /// `/config/automation/edit/<id>`, or `/config/automation/edit/new` when `id` is `nil`, with
    /// `?expanded=1` and the `add_automation_element` query.
    case automationEditor(id: String?, isExpanded: Bool = false, add: AutomationsAddElement? = nil)
    /// `/config/automation/show/<entity_id>`: an automation that is not in `automations.yaml` or
    /// has no id, read-only.
    case automationShow(entityId: String)
    /// `/config/automation/trace/<id>`, with `?run_id=`.
    case automationTrace(id: String, runId: String? = nil)
    /// `/config/script/edit/<object id>`, or `/config/script/edit/new`.
    case scriptEditor(id: String?, isExpanded: Bool = false, add: AutomationsAddElement? = nil)
    /// `/config/script/show/<entity_id>`.
    case scriptShow(entityId: String)
    /// `/config/script/trace/<object id>`, with `?run_id=`.
    case scriptTrace(id: String, runId: String? = nil)
    /// `/config/scene/edit/<id>`, or `/config/scene/edit/new`.
    case sceneEditor(id: String?)
    /// `/config/blueprint` and `/config/blueprint/dashboard`.
    case blueprints
    /// `/config/blueprint/dashboard/import`, with `?blueprint_url=`: the address a blueprint is
    /// imported from, already filled in.
    case blueprintImport(url: String?)
    /// `/config/blueprint/edit/<path>`.
    case blueprintEditor(path: String)

    /// Reads a frontend address: its path, and the query the page reads. `nil` for an address
    /// that is none of these pages: the lists (`/config/automation`, `…/dashboard`) among them.
    public init?(address: String) {
        guard let components = URLComponents(string: address) else {
            return nil
        }
        let query = components.queryItems ?? []
        func value(_ name: String) -> String? {
            query.first { $0.name == name }?.value.flatMap { $0.isEmpty ? nil : $0 }
        }
        var parts = components.path.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard parts.count >= 2, parts.removeFirst() == "config" else {
            return nil
        }
        let section = parts.removeFirst()
        let page = parts.isEmpty ? nil : parts.removeFirst()
        // What is left is one id, which for a blueprint is a path with slashes of its own.
        let tail = parts.joined(separator: "/")
        let id = tail.isEmpty ? nil : tail
        let isExpanded = value("expanded") == "1"
        let add = AutomationsAddElement(queryItems: query)
        switch (section, page, id) {
        case ("automation", "edit", "new"):
            self = .automationEditor(id: nil, isExpanded: isExpanded, add: add)
        case let ("automation", "edit", id?):
            self = .automationEditor(id: id, isExpanded: isExpanded, add: nil)
        case let ("automation", "show", id?):
            self = .automationShow(entityId: id)
        case let ("automation", "trace", id?):
            self = .automationTrace(id: id, runId: value("run_id"))
        case ("script", "edit", "new"):
            self = .scriptEditor(id: nil, isExpanded: isExpanded, add: add)
        case let ("script", "edit", id?):
            self = .scriptEditor(id: id, isExpanded: isExpanded, add: nil)
        case let ("script", "show", id?):
            self = .scriptShow(entityId: id)
        case let ("script", "trace", id?):
            self = .scriptTrace(id: id, runId: value("run_id"))
        case ("scene", "edit", "new"):
            self = .sceneEditor(id: nil)
        case let ("scene", "edit", id?):
            self = .sceneEditor(id: id)
        case ("blueprint", nil, nil), ("blueprint", "dashboard", nil):
            self = .blueprints
        case ("blueprint", "dashboard", "import"):
            self = .blueprintImport(url: value("blueprint_url"))
        case let ("blueprint", "edit", id?):
            self = .blueprintEditor(path: id)
        default:
            return nil
        }
    }

    /// Whether the page edits an automation, a script or a scene, and is not one that shows it
    /// read-only, its traces or a blueprint.
    public var isEditor: Bool {
        switch self {
        case .automationEditor, .scriptEditor, .sceneEditor: true
        case .automationShow, .automationTrace, .scriptShow, .scriptTrace, .blueprints, .blueprintImport,
             .blueprintEditor: false
        }
    }

    /// The page's address on the server, as the frontend writes it.
    public var address: String {
        var components = URLComponents()
        var query: [URLQueryItem] = []
        func editor(_ section: String, _ id: String?, _ isExpanded: Bool, _ add: AutomationsAddElement?) -> String {
            if isExpanded {
                query.append(URLQueryItem(name: "expanded", value: "1"))
            }
            if id == nil, let add {
                query.append(contentsOf: add.queryItems)
            }
            return "/config/\(section)/edit/\(id ?? "new")"
        }
        func run(_ runId: String?) {
            if let runId {
                query.append(URLQueryItem(name: "run_id", value: runId))
            }
        }
        switch self {
        case let .automationEditor(id, isExpanded, add):
            components.path = editor("automation", id, isExpanded, add)
        case let .automationShow(entityId):
            components.path = "/config/automation/show/\(entityId)"
        case let .automationTrace(id, runId):
            components.path = "/config/automation/trace/\(id)"
            run(runId)
        case let .scriptEditor(id, isExpanded, add):
            components.path = editor("script", id, isExpanded, add)
        case let .scriptShow(entityId):
            components.path = "/config/script/show/\(entityId)"
        case let .scriptTrace(id, runId):
            components.path = "/config/script/trace/\(id)"
            run(runId)
        case let .sceneEditor(id):
            components.path = "/config/scene/edit/\(id ?? "new")"
        case .blueprints:
            components.path = "/config/blueprint/dashboard"
        case let .blueprintImport(url):
            components.path = "/config/blueprint/dashboard/import"
            if let url {
                query.append(URLQueryItem(name: "blueprint_url", value: url))
            }
        case let .blueprintEditor(path):
            components.path = "/config/blueprint/edit/\(path)"
        }
        components.queryItems = query.isEmpty ? nil : query
        return components.string ?? components.path
    }

    /// The route that edits, or shows, the automation, script or scene an entity is: by its id when
    /// it has one (a script's is its object id), read-only by its entity id otherwise. `nil` for a
    /// scene without an id, which has no page, and for any other entity.
    public static func editor(entityId: String, configId: String?) -> AutomationsRoute? {
        switch ConfigAutomationKind(entityId: entityId) {
        case .automation:
            configId.map { .automationEditor(id: $0) } ?? .automationShow(entityId: entityId)
        case .script:
            .scriptEditor(id: entityId.split(separator: ".", maxSplits: 1).last.map(String.init))
        case .scene:
            configId.map { .sceneEditor(id: $0) }
        case nil:
            nil
        }
    }
}
