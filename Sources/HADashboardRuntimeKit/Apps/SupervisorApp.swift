import Foundation

/// An app of the Supervisor, as `/addons` lists it (`HassioAddonInfo`) or as `/addons/<slug>/info`
/// describes it (`HassioAddonDetails`, or `StoreAddonDetails` for one that is not installed).
///
/// The fields are kept as the server sent them, so that what an event changes is laid over them
/// as the frontend does (`{ ...addon, ...update }`), and read by name.
public struct SupervisorApp: Equatable, Sendable, Identifiable {
    public var fields: [String: HADashboardValue]

    public init(fields: [String: HADashboardValue]) {
        self.fields = fields
    }

    public init(value: HADashboardValue) {
        self.fields = value.objectValue ?? [:]
    }

    /// The apps of an answer to `/addons`.
    public static func list(from value: HADashboardValue) -> [SupervisorApp] {
        (value["addons"]?.arrayValue ?? []).map(SupervisorApp.init(value:)).filter { !$0.slug.isEmpty }
    }

    /// The app with the fields of an event laid over its own.
    public func applying(_ update: [String: HADashboardValue]) -> SupervisorApp {
        SupervisorApp(fields: fields.merging(update) { _, new in new })
    }

    private func text(_ key: String) -> String? {
        guard let value = fields[key], !value.isNull else {
            return nil
        }
        return value.stringValue
    }

    private func flag(_ key: String) -> Bool {
        fields[key]?.boolValue ?? false
    }

    // MARK: What the list shows

    public var id: String { slug }
    public var slug: String { text("slug") ?? "" }
    public var name: String { text("name") ?? "" }
    public var summary: String { text("description") ?? "" }
    public var stage: AppStage { AppStage(text("stage")) }
    public var state: AppState { AppState(text("state")) }
    /// The version installed; `nil` for an app that is not.
    public var version: String? { text("version").flatMap { $0.isEmpty ? nil : $0 } }
    public var latestVersion: String? { text("version_latest") }
    public var isInstalled: Bool { version != nil }
    /// Whether the store lists the app as installed (`installed` of `StoreAddon`).
    public var isInstalledInStore: Bool { flag("installed") }
    /// The repository the app comes from, by its slug.
    public var repository: String { text("repository") ?? "" }
    public var isUpdateAvailable: Bool { flag("update_available") }
    public var hasIcon: Bool { flag("icon") }
    public var hasLogo: Bool { flag("logo") }
    /// Whether the app can be installed on this system; an app that does not say is taken to be.
    public var isAvailable: Bool { fields["available"]?.boolValue ?? true }
    /// Whether the app's image is built on this system, so can be built again.
    public var isBuiltLocally: Bool { flag("build") }
    public var isSystemManaged: Bool { flag("system_managed") }
    public var url: String? { text("url") }

    /// The app's name, without the "[deprecated]" a deprecated one ends with (`getAppDisplayName`).
    public var displayName: String {
        guard stage == .deprecated,
              let range = name.range(of: #"\s*\[deprecated\]\s*$"#, options: [.regularExpression, .caseInsensitive])
        else {
            return name
        }
        return String(name[..<range.lowerBound])
    }

    // MARK: What the app's page shows

    public var hasChangelog: Bool { flag("changelog") }
    public var hasDocumentation: Bool { flag("documentation") }
    public var longDescription: String? { text("long_description").flatMap { $0.isEmpty ? nil : $0 } }
    public var rating: Int { fields["rating"]?.intValue ?? 0 }
    public var boot: AppBoot { AppBoot(text("boot")) }
    public var startup: AppStartup { AppStartup(text("startup")) }
    public var hasWatchdog: Bool { flag("watchdog") }
    public var isAutoUpdated: Bool { flag("auto_update") }
    public var hasIngress: Bool { flag("ingress") }
    public var showsInSidebar: Bool { flag("ingress_panel") }
    /// Whether protection mode is on; `nil` for an app whose info does not say (one from the store).
    public var isProtected: Bool? { fields["protected"]?.boolValue }
    public var hostname: String? { text("hostname") }
    public var webUI: String? { text("webui").flatMap { $0.isEmpty ? nil : $0 } }
    public var usesHostNetwork: Bool { flag("host_network") }
    public var hasFullAccess: Bool { flag("full_access") }
    public var usesHomeAssistantAPI: Bool { flag("homeassistant_api") }
    public var usesSupervisorAPI: Bool { flag("hassio_api") }
    public var role: AppRole { AppRole(text("hassio_role")) }
    /// The role as the server wrote it, for a role this version has no word for.
    public var roleName: String { text("hassio_role") ?? "" }
    public var usesDockerAPI: Bool { flag("docker_api") }
    public var usesHostPID: Bool { flag("host_pid") }
    /// An installed app's profile; an app from the store only says whether it has one, which reads
    /// as ``AppArmor/unknown``.
    public var appArmor: AppArmor { AppArmor(text("apparmor")) }
    public var usesAuthAPI: Bool { flag("auth_api") }
    public var isSigned: Bool { flag("signed") }

    public var isRunning: Bool { state == .started }

    // MARK: What the app's configuration shows

    /// The app's own options, as they are saved.
    public var options: [String: HADashboardValue] { fields["options"]?.objectValue ?? [:] }
    /// What the options are made of, as the Supervisor describes them; `nil` for an app that does
    /// not say.
    public var schema: [HADashboardValue]? { fields["schema"]?.arrayValue }
    /// The port of the host each of the app's ports is reached at, `nil` for a port that is not;
    /// `nil` for an app with no ports.
    public var network: [String: Int?]? {
        guard let ports = fields["network"]?.objectValue else {
            return nil
        }
        return ports.mapValues(\.intValue)
    }

    public var hasAudio: Bool { flag("audio") }
    public var audioInput: String? { text("audio_input") }
    public var audioOutput: String? { text("audio_output") }

    /// Whether the app has anything of its own to set (`hasConfiguration`).
    public var hasOptions: Bool { !options.isEmpty || !(schema ?? []).isEmpty }

    /// What a port of the app is for, in a language or else in English, or as the app itself
    /// describes it, or else its name (`_computeHelper` of the network card).
    public func portDescription(_ port: String, language: String) -> String {
        fields["translations"]?[language]?["network"]?[port]?.stringValue
            ?? fields["translations"]?["en"]?["network"]?[port]?.stringValue
            ?? fields["network_description"]?[port]?.stringValue
            ?? port
    }

    /// The words of an option in a language or else in English: its name and what it is for
    /// (`_getTranslationEntry`), an option of a group of options by the group's name before its own.
    public func optionTranslation(
        _ name: String,
        path: [String] = [],
        language: String
    ) -> (name: String?, description: String?) {
        for language in [language, "en"] {
            var parent = fields["translations"]?[language]?["configuration"]
            for key in path {
                parent = parent?[key]?["fields"]
            }
            if let entry = parent?[name] {
                return (entry["name"]?.stringValue, entry["description"]?.stringValue)
            }
        }
        return (nil, nil)
    }

    /// Whether the app's own page is offered through the server (`_computeShowIngressUI`).
    public var showsIngressUI: Bool { hasIngress && isRunning }

    /// Whether the app's own page is offered at its own address (`_computeShowWebUI`).
    public var showsWebUI: Bool { !hasIngress && webUI != nil && isRunning }

    /// Whether the app asks for what protection mode holds back (`_computeUsesProtectedOptions`).
    public var usesProtectedOptions: Bool { usesDockerAPI || hasFullAccess || usesHostPID }

    /// The chips of the app's page, in the frontend's order.
    public var capabilities: [AppCapability] {
        var capabilities: [AppCapability] = []
        if stage != .stable {
            capabilities.append(.stage)
        }
        capabilities.append(.rating)
        if usesHostNetwork { capabilities.append(.hostNetwork) }
        if hasFullAccess { capabilities.append(.fullAccess) }
        if usesHomeAssistantAPI { capabilities.append(.homeAssistantAPI) }
        if usesSupervisorAPI, role == .manager || role == .admin { capabilities.append(.supervisorAPI) }
        if usesDockerAPI { capabilities.append(.dockerAPI) }
        if usesHostPID { capabilities.append(.hostPID) }
        if text("apparmor") != AppArmor.default.rawValue { capabilities.append(.appArmor) }
        if usesAuthAPI { capabilities.append(.authAPI) }
        if hasIngress { capabilities.append(.ingress) }
        if isSigned { capabilities.append(.signed) }
        return capabilities
    }

    /// Where the app's own page is, for an app that serves it itself: its `webui` with the server's
    /// host in place of `[HOST]`, when that is an http or https address (`_pathWebui`).
    public func webUIAddress(host: String) -> String? {
        guard let address = webUI?.replacingOccurrences(of: "[HOST]", with: host),
              let scheme = URL(string: address)?.scheme?.lowercased(), scheme == "http" || scheme == "https" else {
            return nil
        }
        return address
    }

    /// Where the server serves the app's icon or logo (`supervisorUrl`), which need no sign-in.
    public var iconPath: String { "/api/hassio/addons/\(slug)/icon" }
    public var logoPath: String { "/api/hassio/addons/\(slug)/logo" }

    /// The part of a changelog between the version installed and the latest (`extractChangelog`):
    /// all of it when it does not name both, or names them out of order.
    public func changelog(from text: String) -> String {
        var content = text
        if content.hasPrefix("# Changelog") {
            content = String(content.dropFirst(12))
        }
        guard let version, let latestVersion, content.contains("# \(version)"),
              content.contains("# \(latestVersion)") else {
            return content
        }
        let newer = content.components(separatedBy: "# \(version)").first ?? content
        return newer.contains("# \(latestVersion)") ? newer : content
    }

    /// The `update` entity of the app's device, which is how the app is updated
    /// (`_findUpdateEntityId`): the device the Supervisor's integration registered for the app
    /// (`["hassio", <slug>]` among its identifiers), and the entity of it in the `update` domain.
    public func updateEntityId(devices: HADashboardValue, entityDevices: [String: String]) -> String? {
        let device = (devices.arrayValue ?? []).first { device in
            (device["identifiers"]?.arrayValue ?? []).contains { pair in
                let pair = pair.arrayValue ?? []
                return pair.count == 2 && pair[0].stringValue == "hassio" && pair[1].stringValue == slug
            }
        }
        guard let deviceId = device?["id"]?.stringValue else {
            return nil
        }
        return entityDevices.filter { $0.value == deviceId && $0.key.hasPrefix("update.") }.keys.sorted().first
    }
}
