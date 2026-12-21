import Foundation

/// What a data entry flow says, looked up in the server's translations as the frontend's flow
/// dialogs look it up (`show-dialog-config-flow.ts`, `show-dialog-options-flow.ts`,
/// `show-dialog-repair-flow.ts`): a step's title and description, a field's label and what it is
/// for, an error, a menu's options, why a flow stopped.
///
/// Each answer is `nil` when the server has no words for it, for the page to fall back on its own.
public struct DataEntryFlowWords: Sendable {
    public let start: DataEntryFlowStart
    /// The server's translations by full key (`component.<domain>.config.step.user.title`), of the
    /// categories the flow's kind is said in, and `title` and `selector`.
    public let translations: [String: String]

    public init(start: DataEntryFlowStart, translations: [String: String]) {
        self.start = start
        self.translations = translations
    }

    /// Where the flow's own words are: `component.<domain>.config`, `.options`,
    /// `.config_subentries.<type>` or `.issues.<issue>.fix_flow`.
    public func prefix(for step: DataEntryFlowStep) -> String {
        let domain = domain(of: step)
        switch start {
        case let .repair(issueDomain, issueId, translationKey, _):
            return "component.\(issueDomain).issues.\(translationKey ?? issueId).fix_flow"
        default:
            switch start.type {
            case .optionsFlow: return "component.\(domain).options"
            case .configSubentriesFlow: return "component.\(domain).config_subentries"
            case .configFlow, .repairFlow, .unknown: return "component.\(domain).config"
            }
        }
    }

    /// The integration a step's words are of. An options flow's handler is the entry it changes,
    /// so its words are the entry's integration's.
    public func domain(of step: DataEntryFlowStep) -> String {
        switch start.type {
        case .optionsFlow: step.translationDomain ?? start.domain
        case .repairFlow: start.domain
        default: step.wordsDomain
        }
    }

    /// The placeholders a step's words are filled with: an issue's own, then the step's.
    public func placeholders(for step: DataEntryFlowStep) -> [String: String] {
        guard case let .repair(_, _, _, issuePlaceholders) = start else {
            return step.descriptionPlaceholders
        }
        return issuePlaceholders.merging(step.descriptionPlaceholders) { $1 }
    }

    /// What the integration is called: `component.<domain>.title`.
    public func integrationTitle(_ domain: String) -> String? {
        translations["component.\(domain).title"]
    }

    /// The title over a form, a menu or a progress: the step's, else the integration's name.
    public func title(of step: DataEntryFlowStep) -> String? {
        if let stepId = step.stepId, let title = word("\(prefix(for: step)).step.\(stepId).title", step) {
            return title
        }
        return start.type == .optionsFlow ? nil : integrationTitle(domain(of: step))
    }

    /// What a form, a menu or an external step says over its content.
    public func description(of step: DataEntryFlowStep) -> String? {
        guard let stepId = step.stepId else {
            return nil
        }
        return word("\(prefix(for: step)).step.\(stepId).description", step)
    }

    /// What a field is called: `data.<name>`, under its section's when it is in one; a section's
    /// own name is `sections.<name>.name`.
    public func label(of field: HADashboardFormField, section: String? = nil, in step: DataEntryFlowStep) -> String {
        guard let stepId = step.stepId else {
            return field.name
        }
        let base = "\(prefix(for: step)).step.\(stepId)"
        if case .expandable = field.kind {
            return word("\(base).sections.\(field.name).name", step) ?? field.name
        }
        let path = section.map { "sections.\($0)." } ?? ""
        return word("\(base).\(path)data.\(field.name)", step) ?? field.name
    }

    /// What a field is for: `data_description.<name>`, or a section's `sections.<name>.description`.
    public func helper(of field: HADashboardFormField, section: String? = nil, in step: DataEntryFlowStep) -> String? {
        guard let stepId = step.stepId else {
            return nil
        }
        let base = "\(prefix(for: step)).step.\(stepId)"
        if case .expandable = field.kind {
            return word("\(base).sections.\(field.name).description", step)
        }
        let path = section.map { "sections.\($0)." } ?? ""
        return word("\(base).\(path)data_description.\(field.name)", step)
    }

    /// What an error the server answered says: `error.<code>`, else the code itself.
    public func error(_ code: String, in step: DataEntryFlowStep) -> String {
        word("\(prefix(for: step)).error.\(code)", step) ?? code
    }

    /// What a selector's option or unit is called, by its translation key:
    /// `component.<domain>.selector.<key>`.
    public func selectorWord(_ key: String, in step: DataEntryFlowStep) -> String? {
        translations["component.\(domain(of: step)).selector.\(key)"]
    }

    /// The submit button's words of a step that names its own: `step.<id>.submit`.
    public func submit(of step: DataEntryFlowStep) -> String? {
        guard let stepId = step.stepId else {
            return nil
        }
        return translations["\(prefix(for: step)).step.\(stepId).submit"]
    }

    /// What a menu's option is called: the server's own name for it, else `menu_options.<option>`.
    public func menuOption(_ option: String, in step: DataEntryFlowStep) -> String {
        if let label = step.menuOptionLabels[option] {
            return label
        }
        guard let stepId = step.stepId else {
            return option
        }
        return word("\(prefix(for: step)).step.\(stepId).menu_options.\(option)", step) ?? option
    }

    /// What is said under a menu's option: `menu_option_descriptions.<option>`.
    public func menuOptionDescription(_ option: String, in step: DataEntryFlowStep) -> String? {
        guard let stepId = step.stepId else {
            return nil
        }
        return word("\(prefix(for: step)).step.\(stepId).menu_option_descriptions.\(option)", step)
    }

    /// Why a flow stopped: `abort.<reason>`.
    public func abortReason(of step: DataEntryFlowStep) -> String? {
        guard let reason = step.reason else {
            return nil
        }
        return word("\(prefix(for: step)).abort.\(reason)", step)
    }

    /// What is said once a flow made what it was for: `create_entry.<description or default>`.
    public func createEntryDescription(of step: DataEntryFlowStep) -> String? {
        word("\(prefix(for: step)).create_entry.\(step.createEntryDescription ?? "default")", step)
    }

    /// What the server is doing while a flow waits: `progress.<action>`.
    public func progressDescription(of step: DataEntryFlowStep) -> String? {
        guard let action = step.progressAction else {
            return nil
        }
        return word("\(prefix(for: step)).progress.\(action)", step)
    }

    /// The words of a key with the step's placeholders filled in.
    private func word(_ key: String, _ step: DataEntryFlowStep) -> String? {
        guard let template = translations[key], !template.isEmpty else {
            return nil
        }
        return Self.fill(template, with: placeholders(for: step))
    }

    /// Fills `{name}` placeholders, as the frontend's message formatting does for plain ones. A
    /// placeholder with no value is left as written.
    public static func fill(_ template: String, with placeholders: [String: String]) -> String {
        guard !placeholders.isEmpty, template.contains("{") else {
            return template
        }
        var result = template
        for (name, value) in placeholders {
            result = result.replacingOccurrences(of: "{\(name)}", with: value)
        }
        return result
    }
}
