import HADashboardKit

/// Old keys under their new names, as the frontend's `migrate…Config` functions write them. The
/// editors ask for the new keys only, so a configuration with old ones is read through here first.
enum DashboardConfigMigrations {
    typealias Config = [String: HADashboardValue]

    /// `name`, `hide_state` and `state_content` became `primary` and `secondary`.
    static func tile(_ config: Config) -> Config {
        guard ["name", "hide_state", "state_content"].contains(where: { isSet($0, in: config) }) else {
            return config
        }
        var config = config
        if !isSet("primary", in: config), let name = config["name"], !name.isNull {
            config["primary"] = content(ofName: name)
        }
        if !isSet("secondary", in: config) {
            if config["hide_state"]?.boolValue == true {
                config["secondary"] = []
            } else if let words = config["state_content"], !words.isNull {
                config["secondary"] = content(ofWords: words)
            }
        }
        for key in ["name", "hide_state", "state_content"] {
            config[key] = nil
        }
        return config
    }

    /// `entities` were what a heading called its badges.
    static func heading(_ config: Config) -> Config {
        guard let entities = config["entities"]?.arrayValue else {
            return config
        }
        var config = config
        config["badges"] = .array((config["badges"]?.arrayValue ?? []) + entities)
        config["entities"] = nil
        return config
    }

    static func area(_ config: Config) -> Config {
        var config = config
        if let path = config["navigation_path"], !path.isNull {
            if !isSet("tap_action", in: config) {
                config["tap_action"] = ["action": "navigate", "navigation_path": path]
            }
            config["navigation_path"] = nil
        }
        if let showsCamera = config["show_camera"], !showsCamera.isNull {
            if !isSet("display_type", in: config) {
                config["display_type"] = showsCamera.boolValue == true ? "camera" : "picture"
            }
            config["show_camera"] = nil
        }
        return config
    }

    /// `state_color` became a value of `color`.
    ///
    /// - Parameter isDefault: Whether the state's colour is what the card has without being asked.
    static func stateColor(_ config: Config, isDefault: Bool = false) -> Config {
        guard let stateColor = config["state_color"], !stateColor.isNull else {
            return config
        }
        var config = config
        if !isSet("color", in: config) {
            config["color"] = stateColor.boolValue == true ? (isDefault ? nil : "state") : "none"
        }
        config["state_color"] = nil
        return config
    }

    /// An entity of an entities card: `format`, `state_color` and `secondary_info`.
    static func row(_ config: Config) -> Config {
        var config = stateColor(timeFormat(config))
        guard let info = config["secondary_info"], !info.isNull else {
            return config
        }
        config["secondary_info"] = nil
        guard !isSet("secondary", in: config), let word = info.stringValue, !word.isEmpty, word != "none" else {
            return config
        }
        let words = [
            "last-changed": "last_changed",
            "last-updated": "last_updated",
            "last-triggered": "last_triggered",
            "position": "current_position",
            "tilt-position": "current_tilt_position",
            "area": "area_name",
        ]
        config["secondary"] = content(ofWords: .string(words[word] ?? word))
        return config
    }

    static func timeFormat(_ config: Config) -> Config {
        guard let format = config["format"], !format.isNull else {
            return config
        }
        var config = config
        if !isSet("time_format", in: config) {
            config["time_format"] = format
        }
        config["format"] = nil
        return config
    }

    /// `name`, `show_state` and `state_content` of a heading's entity became its `content`.
    static func headingBadge(_ config: Config) -> Config {
        let old = ["name", "show_state", "state_content"]
        guard old.contains(where: { isSet($0, in: config) }) else {
            return config
        }
        var config = config
        if !isSet("content", in: config) {
            if config["show_state"]?.boolValue == false {
                config["content"] = []
            } else if let words = config["state_content"], !words.isNull {
                config["content"] = content(ofWords: words) { word in
                    word == "name" && isSet("name", in: config)
                        ? nameItems(config["name"])
                        : contentItems(ofWord: word)
                }
            }
        }
        for key in old {
            config[key] = nil
        }
        return config
    }

    /// `name`, `show_name`, `show_state`, `state_content` and `display_type` of an entity's badge
    /// became its `label` and `content`.
    static func badge(_ config: Config) -> Config {
        let old = ["name", "show_name", "show_state", "state_content", "display_type"]
        guard old.contains(where: { isSet($0, in: config) }) else {
            return config
        }
        var config = config
        let display = config["display_type"]?.stringValue
        let showsName = config["show_name"]?.boolValue ?? (display == "complete")
        let showsState = config["show_state"]?.boolValue ?? (display != "minimal")
        let name = isSet("name", in: config) ? content(ofName: config["name"] ?? .null) : defaultName
        if !isSet("label", in: config), showsName, showsState {
            config["label"] = name
        }
        if !isSet("content", in: config) {
            if showsState {
                if let words = config["state_content"], !words.isNull {
                    config["content"] = content(ofWords: words) { word in
                        word == "name" ? DashboardContentNotation.content.items(name) : contentItems(ofWord: word)
                    }
                }
            } else {
                config["content"] = showsName ? name : []
            }
        }
        for key in old {
            config[key] = nil
        }
        return config
    }

    /// A `state-label` badge, which became an entity's badge that says its name.
    static func stateLabelBadge(_ config: Config) -> Config {
        var config = config
        config["type"] = "entity"
        if !isSet("show_name", in: config) {
            config["show_name"] = true
        }
        return badge(config)
    }

    // MARK: Pieces

    /// The frontend's `DEFAULT_NAME_PARTS`: the device, and what it is on it.
    static let defaultName: HADashboardValue = [
        ["type": "name", "name": "device"], ["type": "name", "name": "entity"],
    ]

    static func content(ofName name: HADashboardValue) -> HADashboardValue {
        if case .string = name {
            return name
        }
        return .array(nameItems(name))
    }

    /// An empty `state_content` says the state, an empty `content` nothing.
    static func content(
        ofWords words: HADashboardValue,
        _ items: (HADashboardValue) -> [HADashboardValue] = contentItems
    ) -> HADashboardValue {
        let words = DashboardContentNotation.words.items(words)
        return .array(words.isEmpty ? [["type": "state"]] : words.flatMap(items))
    }

    private static func nameItems(_ name: HADashboardValue?) -> [HADashboardValue] {
        DashboardContentNotation.name.items(name).compactMap {
            DashboardContentNotation.name.part($0).value
        }
    }

    private static func contentItems(ofWord word: HADashboardValue) -> [HADashboardValue] {
        DashboardContentNotation.words.part(word).value.map { [$0] } ?? []
    }

    static func isSet(_ key: String, in config: Config) -> Bool {
        config[key].map { !$0.isNull } ?? false
    }
}
