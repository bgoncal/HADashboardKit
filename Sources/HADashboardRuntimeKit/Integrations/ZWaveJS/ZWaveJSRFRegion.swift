import Foundation

/// The radio region a controller is set to (`RFRegion`).
public enum ZWaveJSRFRegion: Int, CaseIterable, Sendable {
    case europe = 0
    case usa = 1
    case australiaNewZealand = 2
    case hongKong = 3
    case india = 5
    case israel = 6
    case russia = 7
    case china = 8
    case usaLongRange = 9
    case europeLongRange = 11
    case japan = 32
    case korea = 33
    /// The region the driver itself does not know, and any this version does not.
    case unknown = 254
    case defaultEU = 255

    /// The case a number the server sent stands for; ``unknown`` for one that stands for none.
    public init(number: Int?) {
        self = number.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The key of the region's name in the frontend's translations
    /// (`ui.panel.config.zwave_js.rf_regions.<key>`).
    public var translationKey: String {
        switch self {
        case .europe: "europe"
        case .usa: "usa"
        case .australiaNewZealand: "australia_new_zealand"
        case .hongKong: "hong_kong"
        case .india: "india"
        case .israel: "israel"
        case .russia: "russia"
        case .china: "china"
        case .usaLongRange: "usa_long_range"
        case .europeLongRange: "europe_long_range"
        case .japan: "japan"
        case .korea: "korea"
        case .unknown: "unknown"
        case .defaultEU: "default_eu"
        }
    }
}
