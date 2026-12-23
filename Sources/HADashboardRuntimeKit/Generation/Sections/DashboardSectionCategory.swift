import Foundation
import HADashboardStrategiesKit

/// The kinds of a device's entities its automatic section can show, in the order it shows them
/// (`DEVICE_SECTION_CATEGORIES`).
public enum DashboardSectionCategory: String, CaseIterable, Sendable {
    case control
    case sensor
    case event
    case config
    case diagnostic
    /// One a section does not show: how an entity is notified, or a part of a voice assistant.
    case unknown

    /// The ones there are to pick from.
    public static let offered: [DashboardSectionCategory] = [.control, .sensor, .event, .config, .diagnostic]
    /// What a section shows when it does not say.
    public static let standard: [DashboardSectionCategory] = [.control, .sensor]

    /// `computeDeviceEntityCategory`.
    init(entry: DashboardEntityRegistryEntry) {
        let domain = DashboardEntityState.domain(of: entry.entityId)
        if DeviceEntityCategory.assistDomains.contains(domain) || domain == Domain.notify.rawValue {
            self = .unknown
        } else if domain == Domain.event.rawValue {
            self = .event
        } else if let category = entry.entityCategory {
            self = DashboardSectionCategory(rawValue: category) ?? .unknown
        } else {
            self = DeviceEntityCategory.sensorDomains.contains(domain) ? .sensor : .control
        }
    }
}
