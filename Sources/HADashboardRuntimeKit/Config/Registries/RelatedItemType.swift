import Foundation

/// The kinds of item `search/related` is asked about and answers with, by the keys it uses.
public enum RelatedItemType: String, CaseIterable, Sendable {
    case area
    case automation
    case automationBlueprint = "automation_blueprint"
    case configEntry = "config_entry"
    case device
    case entity
    case floor
    case group
    case integration
    case label
    case person
    case scene
    case script
    case scriptBlueprint = "script_blueprint"
}
