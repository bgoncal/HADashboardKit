import Foundation

/// The strategies that write a section's cards (`SECTION_STRATEGY_TYPES`).
public enum DashboardSectionStrategyType: String, CaseIterable, Sendable {
    case commonControls = "common-controls"
    case device
    case entities
    /// One somebody else wrote, or a newer Home Assistant has.
    case unknown

    /// The ones that come with Home Assistant.
    public static let builtIn: [DashboardSectionStrategyType] = [.commonControls, .device, .entities]

    public init(type: String?) {
        self = type.flatMap(DashboardSectionStrategyType.init(rawValue:)) ?? .unknown
    }
}
