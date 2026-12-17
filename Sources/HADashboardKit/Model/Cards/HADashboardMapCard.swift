import Foundation

/// The `map` card: entities with a location, zones and the paths they took, on a map.
/// `MapCardConfig` in the frontend.
public struct HADashboardMapCard: Equatable, Sendable {
    public let title: String?
    /// The card's shape: `16:9`, `50%` or `1.78`.
    public let aspectRatio: String?
    public let autoFits: Bool?
    public let fitsZones: Bool?
    public let showsZoneRadius: Bool?
    public let defaultZoom: Int?
    public let showsAll: Bool?
    public let entities: [HADashboardMapEntity]
    /// How far back the card looks.
    public let hoursToShow: Double?
    public let geoLocationSources: [HADashboardGeoLocationSource]
    public let usesDarkMode: Bool?
    public let themeMode: HADashboardThemeMode?
    /// The map's style: the name of one of the frontend's, or a style of the user's.
    public let mapStyle: HADashboardValue?
    public let clustersMarkers: Bool?
    public let conditions: [HADashboardCondition]
    public let showsScaleRuler: Bool?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.aspectRatio = value["aspect_ratio"]?.stringValue
        self.autoFits = value["auto_fit"]?.boolValue
        self.fitsZones = value["fit_zones"]?.boolValue
        self.showsZoneRadius = value["show_zone_radius"]?.boolValue
        self.defaultZoom = value["default_zoom"]?.intValue
        self.showsAll = value["show_all"]?.boolValue
        self.entities = HADashboardMapEntity.list(from: value["entities"])
        self.hoursToShow = value["hours_to_show"]?.doubleValue
        self.geoLocationSources = HADashboardGeoLocationSource.list(from: value["geo_location_sources"])
        self.usesDarkMode = value["dark_mode"]?.boolValue
        self.themeMode = value.word("theme_mode", unknown: .unknown)
        self.mapStyle = value["map_style"]
        self.clustersMarkers = value["cluster"]?.boolValue
        self.conditions = HADashboardCondition.list(from: value["conditions"])
        self.showsScaleRuler = value["scale_ruler"]?.boolValue
    }
}
