import Foundation

/// The repositories the Supervisor comes with, by slug: they are always there, so the page that
/// manages the repositories does not list them (`_filteredRepositories` of
/// `ha-config-apps-repositories.ts`).
public enum AppBuiltInRepository: String, CaseIterable, Sendable {
    case core
    case local
    /// Home Assistant Community Apps.
    case community = "a0d7b954"
    /// ESPHome.
    case esphome = "5c53de3b"
    /// Music Assistant.
    case musicAssistant = "d5369777"
    case unknown

    /// The built-in repository of a slug; `unknown` for one that was added.
    public init(slug: String) {
        self = AppBuiltInRepository(rawValue: slug) ?? .unknown
    }
}
