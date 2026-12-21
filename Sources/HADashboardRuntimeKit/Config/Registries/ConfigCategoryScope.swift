import Foundation

/// The pages a category belongs to: each keeps categories of its own.
public enum ConfigCategoryScope: String, CaseIterable, Sendable {
    case automation
    case scene
    case script
    case helpers
}
