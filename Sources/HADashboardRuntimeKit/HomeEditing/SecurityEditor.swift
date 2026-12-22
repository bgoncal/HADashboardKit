import Foundation

/// The security summary's editor (`dialog-edit-security`, both of its sections): the favourite
/// entities pinned to the top of the page and the entities that alert, from what the frontend
/// keeps for everyone under `security`, and what is saved back.
///
/// Only a list that was changed is written, as the frontend saves the one section its dialog
/// shows; everything else kept under `security` (what is hidden from the page) is saved back as
/// it was, and a list left empty is not written at all.
public struct SecurityEditor: Equatable, Sendable {
    /// What was kept under `security` when the editor opened.
    public let config: [String: HADashboardValue]
    public private(set) var favoriteEntities: [String]
    /// The alerts as they are saved, each `{entity, severity?}`.
    public private(set) var alertEntities: [HADashboardValue]

    private let initialFavorites: [String]
    private let initialAlerts: [HADashboardValue]

    /// - Parameter config: What `frontend/get_system_data` holds under `security`, `null` when
    ///   nothing was saved yet.
    public init(config: HADashboardValue?) {
        let config = config?.objectValue ?? [:]
        self.config = config
        favoriteEntities = config["favorite_entities"]?.arrayValue?.compactMap(\.stringValue) ?? []
        alertEntities = config["alert_entities"]?.arrayValue ?? []
        initialFavorites = favoriteEntities
        initialAlerts = alertEntities
    }

    /// Whether anything differs from what the editor opened with: "Save" waits for it.
    public var isDirty: Bool {
        favoriteEntities != initialFavorites || alertEntities != initialAlerts
    }

    /// What is saved under `security` (`_save`, then the panel's `{...config, ...changes}`).
    public var savedConfig: HADashboardValue {
        var saved = config
        if favoriteEntities != initialFavorites {
            saved["favorite_entities"] = favoriteEntities.isEmpty ? nil : .array(favoriteEntities.map { .string($0) })
        }
        if alertEntities != initialAlerts {
            saved["alert_entities"] = alertEntities.isEmpty ? nil : .array(alertEntities)
        }
        return .object(saved)
    }

    // MARK: Favourites

    /// Adds an entity at the end, unless it is a favourite already.
    public mutating func addFavorite(_ entityId: String) {
        guard !entityId.isEmpty, !favoriteEntities.contains(entityId) else {
            return
        }
        favoriteEntities.append(entityId)
    }

    public mutating func removeFavorite(at index: Int) {
        guard favoriteEntities.indices.contains(index) else {
            return
        }
        favoriteEntities.remove(at: index)
    }

    public mutating func moveFavorites(fromOffsets source: IndexSet, toOffset destination: Int) {
        favoriteEntities = HomeEditor.moved(favoriteEntities, fromOffsets: source, toOffset: destination)
    }

    // MARK: Alerts

    /// The alerts, each with its place in ``alertEntities``. An item that names no entity has no
    /// row, keeps its place and is saved back as it is.
    public var alerts: [(index: Int, alert: SecurityAlertEntity)] {
        alertEntities.enumerated().compactMap { index, item in
            SecurityAlertEntity.list(from: [item]).first.map { (index, $0) }
        }
    }

    /// The entities that alert already, which the picker of a new one leaves out.
    public var alertEntityIds: [String] {
        alerts.map(\.alert.entity)
    }

    /// `_add`: an entity at the end with the severity of its kind, unless it alerts already.
    public mutating func addAlert(_ entityId: String) {
        guard !entityId.isEmpty, !alertEntityIds.contains(entityId) else {
            return
        }
        alertEntities.append(["entity": .string(entityId)])
    }

    public mutating func removeAlert(at index: Int) {
        guard alertEntities.indices.contains(index) else {
            return
        }
        alertEntities.remove(at: index)
    }

    /// `_severityChanged`: the alert keeps everything else it was saved with.
    public mutating func setSeverity(_ severity: SecurityAlertSeverity, at index: Int) {
        guard alertEntities.indices.contains(index), var fields = alertEntities[index].objectValue,
              severity != .unknown
        else {
            return
        }
        fields["severity"] = .string(severity.rawValue)
        alertEntities[index] = .object(fields)
    }

    /// Moves rows of ``alerts``: an item with no row stays where it is among the others.
    public mutating func moveAlerts(fromOffsets source: IndexSet, toOffset destination: Int) {
        let places = alerts.map(\.index)
        let order = HomeEditor.moved(places, fromOffsets: source, toOffset: destination)
        var next = alertEntities
        for (place, from) in zip(places, order) {
            next[place] = alertEntities[from]
        }
        alertEntities = next
    }

    /// The entities a favourite can be picked from: the ones the security page shows
    /// (`isSecurityPanelEntity`).
    public static func favoriteCandidates(in hass: HomeAssistantSnapshot) -> [String] {
        HomeSummary.security.filters.find(in: hass)
    }

    /// The entities an alert can be picked from: of the security page's, the kinds that have a
    /// state that says something is wrong.
    public static func alertCandidates(in hass: HomeAssistantSnapshot) -> [String] {
        favoriteCandidates(in: hass).filter { SecurityAlertDomain(entityId: $0) != .unknown }
    }
}
