import Foundation
import HAKit

/// The states an entity can be in, or the values one of its attributes can have, as far as the
/// frontend knows them: its `getStates` and `getStatesDomain`, in its order.
public enum DashboardEntityStates {
    /// What every entity can be: `unavailable` and `unknown`.
    public static let common = ["unavailable", "unknown"]

    /// The states of a domain, or the values of an attribute of its entities.
    ///
    /// - Parameter zones: The names of the zones, for the domains whose state is where they are.
    public static func states(ofDomain domain: String, attribute: String? = nil, zones: [String] = []) -> [String] {
        if let attribute {
            return fixedAttributes[domain]?[attribute] ?? []
        }
        let states = common + (fixed[domain] ?? [])
        return trackers.contains(domain) ? states + zones : states
    }

    /// The states of an entity, or the values of one of its attributes: its domain's, and those it
    /// lists itself.
    public static func states(of entity: HAEntity, attribute: String? = nil, zones: [String] = []) -> [String] {
        let attributes = entity.attributes.dictionary
        var states = Self.states(ofDomain: entity.domain, attribute: attribute, zones: zones)
        let key = attribute ?? ownState
        // A sensor's options say something only of one whose device class is `enum`.
        let listsOptions = entity.domain != "sensor" || attributes["device_class"] as? String == "enum"
        if listsOptions, let list = optionsAttributes[entity.domain]?[key], let options = attributes[list] as? [Any] {
            states += ordered(options.map { "\($0)" }, domain: entity.domain, attribute: attribute)
        }
        var seen: Set<String> = []
        return states.filter { seen.insert($0).inserted }
    }

    /// The attribute that lists the values another one (or the state, without one) can have.
    public static func optionsAttribute(ofDomain domain: String, attribute: String? = nil) -> String? {
        optionsAttributes[domain]?[attribute ?? ownState]
    }

    /// The options in the order the frontend always lists them, whatever the entity's.
    private static func ordered(_ options: [String], domain: String, attribute: String?) -> [String] {
        guard let order = orders[domain], attribute == nil || domain == "water_heater" else {
            return options
        }
        var known = options.filter(order.contains).sorted {
            (order.firstIndex(of: $0) ?? 0) < (order.firstIndex(of: $1) ?? 0)
        }
        return options.map { order.contains($0) ? known.removeFirst() : $0 }
    }

    private static let ownState = "_"
    private static let trackers: Set<String> = ["device_tracker", "person"]

    /// `HVAC_MODES` and `OPERATION_MODES`.
    private static let orders: [String: [String]] = [
        "climate": ["auto", "heat_cool", "heat", "cool", "dry", "fan_only", "off"],
        "water_heater": ["electric", "gas", "heat_pump", "eco", "performance", "high_demand", "off"],
    ]

    /// `FIXED_DOMAIN_STATES`.
    private static let fixed: [String: [String]] = [
        "alarm_control_panel": [
            "armed_away", "armed_custom_bypass", "armed_home", "armed_night", "armed_vacation", "arming", "disarmed",
            "disarming", "pending", "triggered",
        ],
        "alert": ["on", "off", "idle"],
        "assist_satellite": ["idle", "listening", "responding", "processing"],
        "automation": ["on", "off"],
        "binary_sensor": ["on", "off"],
        "calendar": ["on", "off"],
        "camera": ["idle", "recording", "streaming"],
        "cover": ["closed", "closing", "open", "opening"],
        "device_tracker": ["home", "not_home"],
        "fan": ["on", "off"],
        "humidifier": ["on", "off"],
        "input_boolean": ["on", "off"],
        "lawn_mower": ["error", "paused", "mowing", "returning", "docked", "idle"],
        "light": ["on", "off"],
        "lock": ["jammed", "locked", "locking", "unlocked", "unlocking", "opening", "open"],
        "media_player": ["off", "on", "idle", "playing", "paused", "standby", "buffering"],
        "person": ["home", "not_home"],
        "plant": ["ok", "problem"],
        "radio_frequency": [],
        "remote": ["on", "off"],
        "schedule": ["on", "off"],
        "script": ["on", "off"],
        "siren": ["on", "off"],
        "sun": ["above_horizon", "below_horizon"],
        "switch": ["on", "off"],
        "timer": ["active", "idle", "paused"],
        "update": ["on", "off"],
        "vacuum": ["cleaning", "docked", "error", "idle", "paused", "returning"],
        "valve": ["closed", "closing", "open", "opening"],
        "weather": [
            "clear-night", "cloudy", "exceptional", "fog", "hail", "lightning-rainy", "lightning", "partlycloudy",
            "pouring", "rainy", "snowy-rainy", "snowy", "sunny", "windy-variant", "windy",
        ],
    ]

    /// `FIXED_DOMAIN_ATTRIBUTE_STATES`.
    private static let fixedAttributes: [String: [String: [String]]] = [
        "alarm_control_panel": [
            "code_format": ["number", "text"],
        ],
        "binary_sensor": [
            "device_class": [
                "battery", "battery_charging", "carbon_monoxide", "cold", "connectivity", "door", "garage_door",
                "gas", "glass_break", "heat", "light", "lock", "moisture", "motion", "moving", "occupancy",
                "opening", "plug", "power", "presence", "problem", "running", "safety", "smoke", "sound", "tamper",
                "update", "vibration", "window",
            ],
        ],
        "button": [
            "device_class": ["restart", "update"],
        ],
        "camera": [
            "frontend_stream_type": ["hls", "web_rtc"],
        ],
        "climate": [
            "hvac_action": ["off", "idle", "preheating", "defrosting", "heating", "cooling", "drying", "fan"],
        ],
        "cover": [
            "device_class": [
                "awning", "blind", "curtain", "damper", "door", "garage", "gate", "shade", "shutter", "window",
            ],
        ],
        "device_tracker": [
            "source_type": ["bluetooth", "bluetooth_le", "gps", "router"],
        ],
        "fan": [
            "direction": ["forward", "reverse"],
        ],
        "humidifier": [
            "device_class": ["humidifier", "dehumidifier"],
            "action": ["off", "idle", "humidifying", "drying"],
        ],
        "media_player": [
            "device_class": ["tv", "speaker", "receiver"],
            "media_content_type": [
                "album", "app", "artist", "channel", "channels", "composer", "contributing_artist", "episode",
                "game", "genre", "image", "movie", "music", "playlist", "podcast", "season", "track", "tvshow",
                "url", "video",
            ],
            "repeat": ["off", "one", "all"],
        ],
        "number": [
            "device_class": ["temperature"],
        ],
        "sensor": [
            "device_class": [
                "apparent_power", "aqi", "battery", "carbon_dioxide", "carbon_monoxide", "current", "date",
                "duration", "energy", "frequency", "gas", "humidity", "illuminance", "monetary", "nitrogen_dioxide",
                "nitrogen_monoxide", "nitrous_oxide", "ozone", "ph", "pm1", "pm10", "pm25", "pm4", "power_factor",
                "power", "pressure", "reactive_power", "signal_strength", "sulphur_dioxide", "temperature",
                "timestamp", "uptime", "volatile_organic_compounds", "volatile_organic_compounds_parts", "voltage",
                "volume_flow_rate",
            ],
            "state_class": ["measurement", "measurement_angle", "total", "total_increasing"],
        ],
        "switch": [
            "device_class": ["outlet", "switch"],
        ],
        "update": [
            "device_class": ["firmware"],
        ],
        "water_heater": [
            "away_mode": ["on", "off"],
        ],
    ]

    /// `DOMAIN_OPTIONS_ATTRIBUTES`, the state itself being `_`.
    private static let optionsAttributes: [String: [String: String]] = [
        "climate": [
            "_": "hvac_modes",
            "fan_mode": "fan_modes",
            "preset_mode": "preset_modes",
            "swing_mode": "swing_modes",
            "swing_horizontal_mode": "swing_horizontal_modes",
        ],
        "cover": ["speed": "supported_speeds"],
        "event": ["event_type": "event_types"],
        "fan": ["preset_mode": "preset_modes"],
        "humidifier": ["mode": "available_modes"],
        "input_select": ["_": "options"],
        "select": ["_": "options"],
        "light": ["effect": "effect_list", "color_mode": "supported_color_modes"],
        "media_player": ["sound_mode": "sound_mode_list", "source": "source_list"],
        "remote": ["current_activity": "activity_list"],
        "sensor": ["_": "options"],
        "vacuum": ["fan_speed": "fan_speed_list"],
        "water_heater": ["_": "operation_list", "operation_mode": "operation_list"],
    ]
}
