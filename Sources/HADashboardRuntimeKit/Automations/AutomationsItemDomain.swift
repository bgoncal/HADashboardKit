import Foundation

/// What has traces and blueprints: automations and scripts (`BlueprintDomain`, a trace's `domain`).
public enum AutomationsItemDomain: String, CaseIterable, Sendable {
    case automation
    case script
    /// A domain this package does not know.
    case unknown

    public init(_ rawValue: String?) {
        self = rawValue.flatMap(AutomationsItemDomain.init(rawValue:)) ?? .unknown
    }

    /// The settings' page that lists it.
    public var kind: ConfigAutomationKind? {
        switch self {
        case .automation: .automation
        case .script: .script
        case .unknown: nil
        }
    }
}
