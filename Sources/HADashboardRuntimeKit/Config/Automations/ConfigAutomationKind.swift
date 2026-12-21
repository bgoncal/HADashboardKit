import Foundation

/// The three pages of the settings' automations section, each listing one domain's entities.
public enum ConfigAutomationKind: String, CaseIterable, Sendable {
    case automation
    case scene
    case script

    public var domain: Domain {
        switch self {
        case .automation: .automation
        case .scene: .scene
        case .script: .script
        }
    }

    /// The scope its categories are kept under.
    public var categoryScope: ConfigCategoryScope {
        switch self {
        case .automation: .automation
        case .scene: .scene
        case .script: .script
        }
    }

    /// The kind an entity is, by its domain.
    public init?(entityId: String) {
        switch Domain(entityId: entityId) {
        case .automation: self = .automation
        case .scene: self = .scene
        case .script: self = .script
        default: return nil
        }
    }
}
