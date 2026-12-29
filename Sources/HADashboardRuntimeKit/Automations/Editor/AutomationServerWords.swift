import Foundation

/// What the server calls the actions, and the integrations' own triggers and conditions, in the
/// user's language: the `services`, `triggers` and `conditions` categories of
/// `frontend/get_translations`, beside the names `get_services` has for the actions an integration
/// names in its own file. The frontend reads the same (`script_i18n.ts`, `automation_i18n.ts`,
/// `ha-service-control`), in that order.
public struct AutomationServerWords: Equatable, Sendable {
    /// The translations read so far, by key: `component.light.services.turn_on.name`.
    public private(set) var resources: [String: String]
    /// What `get_services` calls each action that it names, by id (`light.turn_on`).
    public private(set) var serverActionNames: [String: String]
    /// Whether the actions' words were read, so they are not asked for again.
    public private(set) var hasActions: Bool
    /// The integrations whose triggers' and conditions' words were read.
    public private(set) var platformDomains: Set<String>
    /// The built-in integrations that only bring a kind of entity (`light`), whose name says
    /// nothing an action's own does not; `nil` until the manifests are read.
    public private(set) var entityDomains: Set<String>?
    /// The icons of the actions and the integrations' triggers and conditions, as
    /// `frontend/get_icons` gives them; a kind that is missing was not read.
    public private(set) var icons: [AutomationIconCategory: HADashboardValue]

    public init(
        resources: [String: String] = [:],
        serverActionNames: [String: String] = [:],
        hasActions: Bool = false,
        platformDomains: Set<String> = [],
        entityDomains: Set<String>? = nil,
        icons: [AutomationIconCategory: HADashboardValue] = [:]
    ) {
        self.resources = resources
        self.serverActionNames = serverActionNames
        self.hasActions = hasActions
        self.platformDomains = platformDomains
        self.entityDomains = entityDomains
        self.icons = icons
    }

    // MARK: Reading the server's answers

    /// The resources of a `frontend/get_translations` answer.
    public static func resources(in answer: HADashboardValue) -> [String: String] {
        (answer["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
    }

    /// The integrations a `get_services` answer has actions of, in order: what the `services`
    /// translations are asked for.
    public static func actionDomains(in services: HADashboardValue) -> [String] {
        (services.objectValue ?? [:]).keys.sorted()
    }

    /// Takes the actions' words: the `get_services` answer and the `services` translations.
    public mutating func addActions(services: HADashboardValue, translations: HADashboardValue?) {
        for (domain, actions) in services.objectValue ?? [:] {
            for (service, description) in actions.objectValue ?? [:] {
                if let name = description["name"]?.stringValue, !name.isEmpty {
                    serverActionNames["\(domain).\(service)"] = name
                }
            }
        }
        if let translations {
            resources.merge(Self.resources(in: translations)) { _, new in new }
        }
        hasActions = true
    }

    /// Takes the words of some integrations' triggers or conditions.
    public mutating func addPlatforms(domains: some Sequence<String>, translations: HADashboardValue) {
        resources.merge(Self.resources(in: translations)) { _, new in new }
        platformDomains.formUnion(domains)
    }

    /// Takes the integrations' manifests (`manifest/list`), for ``rowActionName(_:domainName:)``.
    public mutating func addManifests(_ manifests: HADashboardValue) {
        entityDomains = Set((manifests.arrayValue ?? []).compactMap { manifest in
            guard manifest["is_built_in"]?.boolValue == true,
                  manifest["integration_type"]?.stringValue == IntegrationType.entity.rawValue else {
                return nil
            }
            return manifest["domain"]?.stringValue
        })
    }

    /// Takes the icons of a `frontend/get_icons` answer.
    public mutating func addIcons(_ category: AutomationIconCategory, answer: HADashboardValue) {
        icons[category] = answer["resources"] ?? [:]
    }

    /// The integrations whose own triggers and conditions a configuration uses, anywhere in it
    /// (`trigger: light.turned_on` is of `light`), in order.
    public static func platformDomains(in config: HADashboardValue) -> [String] {
        var found: Set<String> = []
        func walk(_ value: HADashboardValue) {
            if let fields = value.objectValue {
                for key in ["trigger", "condition"] {
                    if let type = fields[key]?.stringValue, let dot = type.firstIndex(of: "."), dot != type.startIndex {
                        found.insert(String(type[..<dot]))
                    }
                }
                fields.values.forEach(walk)
            } else if let items = value.arrayValue {
                items.forEach(walk)
            }
        }
        walk(config)
        return found.sorted()
    }

    // MARK: Words

    private static func parts(_ id: String) -> (domain: String, name: String)? {
        let parts = id.split(separator: ".", maxSplits: 1).map(String.init)
        return parts.count == 2 ? (parts[0], parts[1]) : nil
    }

    private func word(_ key: String) -> String? {
        resources[key].flatMap { $0.isEmpty ? nil : $0 }
    }

    /// What an action is called on its own ("Turn on"): the translation, else the name its
    /// integration gave it. `nil` for an action the server has no name for.
    public func serviceName(_ id: String) -> String? {
        guard let (domain, service) = Self.parts(id) else {
            return nil
        }
        return word("component.\(domain).services.\(service).name") ?? serverActionNames[id]
    }

    /// What a row says an action is ("Light: Turn on"): its integration's name, then its own
    /// (`describeAction`). `nil` for an action the server has no name for, which is said by its id.
    public func actionName(_ id: String, domainName: (String) -> String) -> String? {
        guard let (domain, _) = Self.parts(id), let name = serviceName(id) else {
            return nil
        }
        return "\(domainName(domain)): \(name)"
    }

    /// What a row says an action is: "Turn on light" by its own name alone when it is one of a
    /// kind of entity, else after its integration's (`shouldShowDomainPrefix`).
    public func rowActionName(_ id: String, domainName: (String) -> String) -> String? {
        if let (domain, _) = Self.parts(id), entityDomains?.contains(domain) == true {
            return serviceName(id)
        }
        return actionName(id, domainName: domainName)
    }

    /// The icon the server names for an action (`light.turn_on`: `mdi:lightbulb-on`) or for an
    /// integration's own trigger or condition, whose main one is under `_`.
    public func iconName(_ category: AutomationIconCategory, id: String) -> String? {
        let parts = id.split(separator: ".", maxSplits: 1).map(String.init)
        guard let domain = parts.first else {
            return nil
        }
        let named = icons[category]?[domain]?[parts.count == 2 ? parts[1] : "_"]
        return named?[category.iconKey]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }

    /// What an action does, in the user's language.
    public func serviceDescription(_ id: String) -> String? {
        Self.parts(id).flatMap { word("component.\($0.domain).services.\($0.name).description") }
    }

    /// What a field of an action is called, and what it is for.
    public func fieldName(_ id: String, field: String) -> String? {
        Self.parts(id).flatMap { word("component.\($0.domain).services.\($0.name).fields.\(field).name") }
    }

    public func fieldDescription(_ id: String, field: String) -> String? {
        Self.parts(id).flatMap { word("component.\($0.domain).services.\($0.name).fields.\(field).description") }
    }

    /// What an integration's own trigger or condition is called (`light.turned_on`: "Light turned
    /// on"); the integration's main one is under `_` (`getTriggerObjectId`).
    public func platformName(kind: AutomationElementKind, key: String) -> String? {
        let category: FrontendTranslationCategory
        switch kind {
        case .trigger: category = .triggers
        case .condition: category = .conditions
        case .action, .unknown: return nil
        }
        let parts = key.split(separator: ".", maxSplits: 1).map(String.init)
        guard let domain = parts.first, !domain.isEmpty else {
            return nil
        }
        return word("component.\(domain).\(category.rawValue).\(parts.count == 2 ? parts[1] : "_").name")
    }

    /// An action's description with the server's translated words where it has them: its name,
    /// what it does, and its fields' names and descriptions (`ha-service-control`).
    public func translated(_ description: AutomationServiceDescription) -> AutomationServiceDescription {
        var translated = description
        let id = description.id
        translated.name = serviceName(id) ?? description.name
        translated.description = serviceDescription(id) ?? description.description
        for field in description.fields.map(\.name) {
            if let name = fieldName(id, field: field) {
                translated.fieldNames[field] = name
            }
            if let text = fieldDescription(id, field: field) {
                translated.fieldDescriptions[field] = text
            }
        }
        return translated
    }

    /// An action as a list to pick from names it: "Light: Turn on", with what it does.
    public func translated(_ action: ServerAction, domainName: (String) -> String) -> ServerAction {
        var translated = action
        translated.name = actionName(action.id, domainName: domainName) ?? action.name
        translated.description = serviceDescription(action.id) ?? action.description
        return translated
    }
}
