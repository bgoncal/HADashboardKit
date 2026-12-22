import Foundation

/// The editor the zones page opens with, when its address asks for one.
public enum RegistriesZoneOpening: Hashable, Sendable {
    /// `/config/zone/new`.
    case new
    /// `/config/zone/edit/<entity id>`: `zone.home` is Home Assistant's own location.
    case zone(entityId: String)
}
