import Foundation
import HADashboardUIKit

/// Reads what the server calls the actions, and the triggers and conditions of the integrations a
/// configuration uses, into the context every automation, script and trace page describes its
/// steps from. The frontend reads the same with `loadBackendTranslation("services")`,
/// `("triggers")` and `("conditions")`; each is asked for once.
@MainActor
enum DashboardAutomationWordsLoader {
    /// - Parameter config: the configuration whose integrations' triggers and conditions are to
    ///   be named, when there is one.
    static func load(from host: some DashboardAutomationsHost, config: HADashboardValue? = nil) async {
        let context = host.context
        if !context.automationWords.hasActions, case let .success(services) = await host.system(.actions) {
            let domains = AutomationServerWords.actionDomains(in: services)
            var translations: HADashboardValue?
            if !domains.isEmpty, case let .success(answer) = await host.dataEntryFlow(
                .translations(category: "services", integrations: domains)
            ) {
                translations = answer
            }
            var words = context.automationWords
            words.addActions(services: services, translations: translations)
            context.automationWords = words
        }
        let missing = config.map(AutomationServerWords.platformDomains(in:))?
            .filter { !context.automationWords.platformDomains.contains($0) } ?? []
        guard !missing.isEmpty else {
            return
        }
        var words = context.automationWords
        for category in ["triggers", "conditions"] {
            if case let .success(answer) = await host.dataEntryFlow(
                .translations(category: category, integrations: missing)
            ) {
                words.addPlatforms(domains: missing, translations: answer)
            }
        }
        context.automationWords = words
    }
}
