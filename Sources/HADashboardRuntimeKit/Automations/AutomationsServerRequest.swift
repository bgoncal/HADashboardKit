import Foundation

/// What the automation, script and scene editors, the traces and the blueprints read from the
/// server or ask it to do, as the frontend does (`src/data/automation.ts`, `script.ts`, `scene.ts`,
/// `trace.ts`, `blueprint.ts`, `device/device_automation.ts`, `config.ts`).
///
/// A configuration is read, written and deleted over the REST API (``method`` and ``path``, with
/// ``body``); everything else is a WebSocket command (``command`` with its fields in ``body``).
public enum AutomationsServerRequest: Equatable, Sendable {
    /// An automation's, script's or scene's stored configuration:
    /// `GET /api/config/<kind>/config/<id>`. The id is the automation's or scene's `id`, a script's
    /// object id.
    case config(kind: ConfigAutomationKind, id: String)
    /// Writes a configuration, making it when the id is new: `POST /api/config/<kind>/config/<id>`
    /// with the whole configuration.
    case save(kind: ConfigAutomationKind, id: String, config: HADashboardValue)
    /// Removes an automation, script or scene: `DELETE /api/config/<kind>/config/<id>`.
    case delete(kind: ConfigAutomationKind, id: String)
    /// The configuration an automation or script runs with, whatever file it is written in:
    /// `automation/config`, `script/config` with the `entity_id`. Answers `{"config": …}`.
    case stateConfig(domain: AutomationsItemDomain, entityId: String)
    /// Checks triggers, conditions and actions without saving them: `validate_config` with those
    /// of `triggers`, `conditions` and `actions` that are given.
    case validate(triggers: HADashboardValue?, conditions: HADashboardValue?, actions: HADashboardValue?)
    /// Whether a condition holds right now: `test_condition`.
    case testCondition(condition: HADashboardValue, variables: HADashboardValue?)
    /// What a device can trigger, be checked for or do: `device_automation/<kind>/list`.
    case deviceAutomations(kind: AutomationElementKind, deviceId: String)
    /// The extra fields of a device trigger, condition or action:
    /// `device_automation/<kind>/capabilities`, the automation under the kind's name.
    case deviceAutomationCapabilities(kind: AutomationElementKind, automation: HADashboardValue)
    /// The runs the server remembers of an automation or script: `trace/list`.
    case traces(domain: AutomationsItemDomain, itemId: String)
    /// One run, step by step: `trace/get`.
    case trace(domain: AutomationsItemDomain, itemId: String, runId: String)
    /// Which run each context id belongs to: `trace/contexts`.
    case traceContexts(domain: AutomationsItemDomain?, itemId: String?)
    /// The blueprints of a domain, by path: `blueprint/list`.
    case blueprints(domain: AutomationsItemDomain)
    /// Reads a blueprint from an address, without keeping it: `blueprint/import`.
    case importBlueprint(url: String)
    /// Keeps a blueprint: `blueprint/save`.
    case saveBlueprint(
        domain: AutomationsItemDomain,
        path: String,
        yaml: String,
        sourceURL: String?,
        allowOverride: Bool?
    )
    /// Removes a blueprint: `blueprint/delete`.
    case deleteBlueprint(domain: AutomationsItemDomain, path: String)
    /// The configuration a blueprint makes with some inputs: `blueprint/substitute`.
    case substituteBlueprint(domain: AutomationsItemDomain, path: String, input: HADashboardValue)
    /// Runs an automation's actions, skipping its conditions: `automation.trigger` with
    /// `skip_condition`.
    case runAutomation(entityId: String)
    /// Turns an automation on or off: `automation.turn_on`, `automation.turn_off`.
    case setAutomationEnabled(entityId: String, isEnabled: Bool)
    /// Runs a script: `script.<object id>` with its variables.
    case runScript(entityId: String, variables: HADashboardValue?)
    /// Activates a scene: `scene.turn_on`.
    case activateScene(entityId: String)
    /// Puts entities in the states given, without a scene: `scene.apply` with `entities`.
    case applyScene(entities: HADashboardValue)
    /// Performs actions as written, once: `execute_script` with them as its `sequence`.
    case runActions(HADashboardValue)

    /// The method of a request sent over REST, `nil` for one sent over the WebSocket.
    public var method: AutomationsHTTPMethod? {
        switch self {
        case .config: .get
        case .save: .post
        case .delete: .delete
        default: nil
        }
    }

    /// The path under `/api/` of a request sent over REST, `nil` for one sent over the WebSocket.
    public var path: String? {
        switch self {
        case let .config(kind, id), let .save(kind, id, _), let .delete(kind, id):
            "config/\(kind.rawValue)/config/\(Self.pathComponent(id))"
        default:
            nil
        }
    }

    /// The type of a WebSocket command, `nil` for a request sent over REST.
    public var command: String? {
        switch self {
        case .config, .save, .delete: nil
        case let .stateConfig(domain, _): "\(domain.rawValue)/config"
        case .validate: "validate_config"
        case .testCondition: "test_condition"
        case let .deviceAutomations(kind, _): "device_automation/\(kind.rawValue)/list"
        case let .deviceAutomationCapabilities(kind, _): "device_automation/\(kind.rawValue)/capabilities"
        case .traces: "trace/list"
        case .trace: "trace/get"
        case .traceContexts: "trace/contexts"
        case .blueprints: "blueprint/list"
        case .importBlueprint: "blueprint/import"
        case .saveBlueprint: "blueprint/save"
        case .deleteBlueprint: "blueprint/delete"
        case .substituteBlueprint: "blueprint/substitute"
        case .runAutomation, .setAutomationEnabled, .runScript, .activateScene, .applyScene: "call_service"
        case .runActions: "execute_script"
        }
    }

    /// What a request is sent with: the body of a REST one, the fields of a WebSocket command
    /// besides its type. `nil` for a request sent with nothing.
    public var body: HADashboardValue? {
        switch self {
        case .config, .delete:
            return nil
        case let .save(_, _, config):
            return config
        case let .stateConfig(_, entityId):
            return ["entity_id": .string(entityId)]
        case let .validate(triggers, conditions, actions):
            return Self.object(["triggers": triggers, "conditions": conditions, "actions": actions])
        case let .testCondition(condition, variables):
            return Self.object(["condition": condition, "variables": variables])
        case let .deviceAutomations(_, deviceId):
            return ["device_id": .string(deviceId)]
        case let .deviceAutomationCapabilities(kind, automation):
            return [kind.rawValue: automation]
        case let .traces(domain, itemId):
            return ["domain": .string(domain.rawValue), "item_id": .string(itemId)]
        case let .trace(domain, itemId, runId):
            return ["domain": .string(domain.rawValue), "item_id": .string(itemId), "run_id": .string(runId)]
        case let .traceContexts(domain, itemId):
            return Self.object([
                "domain": domain.map { .string($0.rawValue) },
                "item_id": itemId.map(HADashboardValue.string),
            ])
        case let .blueprints(domain):
            return ["domain": .string(domain.rawValue)]
        case let .importBlueprint(url):
            return ["url": .string(url)]
        case let .saveBlueprint(domain, path, yaml, sourceURL, allowOverride):
            return Self.object([
                "domain": .string(domain.rawValue),
                "path": .string(path),
                "yaml": .string(yaml),
                "source_url": sourceURL.map(HADashboardValue.string),
                "allow_override": allowOverride.map(HADashboardValue.bool),
            ])
        case let .deleteBlueprint(domain, path):
            return ["domain": .string(domain.rawValue), "path": .string(path)]
        case let .substituteBlueprint(domain, path, input):
            return ["domain": .string(domain.rawValue), "path": .string(path), "input": input]
        case let .runAutomation(entityId):
            return Self.service("automation", "trigger", ["entity_id": .string(entityId), "skip_condition": true])
        case let .setAutomationEnabled(entityId, isEnabled):
            return Self.service("automation", isEnabled ? "turn_on" : "turn_off", ["entity_id": .string(entityId)])
        case let .runScript(entityId, variables):
            let objectId = entityId.split(separator: ".", maxSplits: 1).last.map(String.init) ?? entityId
            return Self.service("script", objectId, variables ?? .object([:]))
        case let .activateScene(entityId):
            return Self.service("scene", "turn_on", ["entity_id": .string(entityId)])
        case let .applyScene(entities):
            return Self.service("scene", "apply", ["entities": entities])
        case let .runActions(actions):
            return ["sequence": actions]
        }
    }

    /// Whether the request changes something on the server or in the home, so is not sent again on
    /// its own.
    public var changesServer: Bool {
        switch self {
        case .config, .stateConfig, .validate, .testCondition, .deviceAutomations, .deviceAutomationCapabilities,
             .traces, .trace, .traceContexts, .blueprints, .importBlueprint, .substituteBlueprint:
            false
        case .save, .delete, .saveBlueprint, .deleteBlueprint, .runAutomation, .setAutomationEnabled, .runScript,
             .activateScene, .applyScene, .runActions:
            true
        }
    }

    /// Whether the request removes or overwrites what cannot be brought back, so is asked about
    /// first.
    public var isDestructive: Bool {
        switch self {
        case .delete, .deleteBlueprint:
            true
        case let .saveBlueprint(_, _, _, _, allowOverride):
            allowOverride == true
        default:
            false
        }
    }

    /// An object of the fields that are given: the frontend leaves out what is `undefined`.
    private static func object(_ fields: [String: HADashboardValue?]) -> HADashboardValue {
        .object(fields.compactMapValues { $0 })
    }

    /// `call_service` as the frontend's `callService` sends it.
    private static func service(_ domain: String, _ service: String, _ data: HADashboardValue) -> HADashboardValue {
        ["domain": .string(domain), "service": .string(service), "service_data": data]
    }

    /// An id as one component of a path.
    private static func pathComponent(_ id: String) -> String {
        var allowed = CharacterSet.urlPathAllowed
        allowed.remove(charactersIn: "/?#")
        return id.addingPercentEncoding(withAllowedCharacters: allowed) ?? id
    }
}
