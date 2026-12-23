import Foundation

/// Which name of an entity a card shows: the frontend's `EntityNameType`.
public enum HADashboardEntityNameType: String, CaseIterable, Equatable, Sendable {
    /// The entity's own name, without its device's in front.
    case entity
    case device
    /// The device the entity's own is a part of.
    case parentDevice = "parent_device"
    case area
    case floor
    case unknown
}
