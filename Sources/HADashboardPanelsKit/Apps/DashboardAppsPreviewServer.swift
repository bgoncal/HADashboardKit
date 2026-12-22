import Foundation
import HADashboardUIKit

/// A stand-in for a server with the Supervisor, for previews and tests: a few apps written from
/// the frontend's types (`HassioAddonInfo`, `HassioAddonDetails`, `HassioStats`), the requests it
/// was sent, and what they change.
@MainActor
public final class DashboardAppsPreviewServer {
    /// Every request the pages sent, in order.
    public private(set) var requests: [AppsServerRequest] = []
    /// The installed apps' info, by slug.
    public var apps: [String: HADashboardValue] = DashboardAppsPreviewServer.installed
    /// The device registry's list: the devices the Supervisor's integration registers for its apps.
    public var devices: HADashboardValue = DashboardAppsPreviewFixtures.devices
    /// The Supervisor's jobs.
    public var jobs: HADashboardValue = ["jobs": []]
    /// What the Supervisor's events' subscription sends, before it ends.
    public var events: [HADashboardValue] = []
    /// A request the server refuses, with what it says.
    public var failure: (request: AppsServerRequest, message: String)?
    /// Whether the saved options of an app are valid.
    public var optionsValidation: HADashboardValue = ["message": "", "valid": true, "pwned": .null]

    public init() {}

    public func answer(_ request: AppsServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        requests.append(request)
        if let failure, failure.request == request {
            return .failure(DashboardPanelError(message: failure.message))
        }
        switch request {
        case .apps:
            let list = apps.keys.sorted().compactMap { apps[$0] }.map { app in
                HADashboardValue.object((app.objectValue ?? [:]).filter { Self.listFields.contains($0.key) })
            }
            return .success(["addons": .array(list)])
        case .jobs:
            return .success(jobs)
        case .reloadStore:
            return .success(.null)
        case let .app(slug):
            return apps[slug].map { .success($0) }
                ?? .failure(DashboardPanelError(message: "App \(slug) does not exist"))
        case .stats:
            return .success(Self.stats)
        case .changelog:
            return .success(.string(Self.changelog))
        case .validateOptions:
            return .success(optionsValidation)
        case let .start(slug):
            change(slug, ["state": "started"])
        case let .stop(slug):
            change(slug, ["state": "stopped"])
        case .restart, .rebuild:
            break
        case let .uninstall(slug, _):
            apps[slug] = nil
        case let .setOption(slug, option):
            change(slug, option.data.objectValue ?? [:])
        case let .setProtected(slug, isProtected):
            change(slug, ["protected": .bool(isProtected)])
        }
        return .success(.null)
    }

    public func events(_ subscription: AppsServerSubscription) -> AsyncStream<HADashboardValue> {
        let events = events
        return AsyncStream { continuation in
            for event in events {
                continuation.yield(event)
            }
            // Then it ends, as a server does that closes the subscription: a page reads on from
            // what it has, and a test of what the events change comes to its end.
            continuation.finish()
        }
    }

    private func change(_ slug: String, _ fields: [String: HADashboardValue]) {
        apps[slug] = apps[slug]?.merging(fields)
    }

    /// An installed app of the fixtures.
    public static func app(_ slug: String) -> SupervisorApp {
        SupervisorApp(value: installed[slug] ?? [:])
    }

    /// The fields of `HassioAddonInfo`: what `/addons` lists of an app.
    static let listFields: Set<String> = [
        "advanced", "available", "build", "description", "detached", "homeassistant", "icon", "logo", "name",
        "repository", "slug", "stage", "state", "system_managed", "update_available", "url", "version_latest",
        "version",
    ]

    public static let stats: HADashboardValue = [
        "blk_read": 0, "blk_write": 0, "cpu_percent": 0.4, "cpu_system_usage": 0, "cpu_usage": 0,
        "memory_limit": 8_233_619_456, "memory_percent": 3.2, "memory_usage": 263_475_822, "network_rx": 0,
        "network_tx": 0, "online_cpus": 4,
    ]

    public static let changelog = """
    # Changelog

    ## 6.5.2

    - Bump Mosquitto to 2.0.22
    - Fix the websocket listener on IPv6

    ## 6.5.1

    - Improve the health check

    ## 6.5.0

    - Add support for customising the listeners
    """

    private static func details(
        slug: String,
        name: String,
        description: String,
        _ fields: [String: HADashboardValue]
    ) -> HADashboardValue {
        let base: [String: HADashboardValue] = [
            "advanced": false, "apparmor": "default", "arch": ["aarch64", "amd64"], "audio": false,
            "audio_input": .null, "audio_output": .null, "auth_api": false, "auto_update": false, "available": true,
            "boot": "auto", "boot_config": "auto", "build": false, "changelog": true,
            "description": .string(description), "detached": false, "devices": [], "devicetree": false,
            "discovery": [], "dns": [], "docker_api": false, "documentation": true, "full_access": false,
            "gpio": false, "hassio_api": false, "hassio_role": "default", "homeassistant": .null,
            "homeassistant_api": false, "host_dbus": false, "host_ipc": false, "host_network": false,
            "host_pid": false, "host_uts": false, "hostname": .string(slug.replacingOccurrences(of: "_", with: "-")),
            "icon": true, "ingress": false, "ingress_entry": .null, "ingress_panel": false, "ingress_port": .null,
            "ingress_url": .null, "ip_address": "172.30.33.2", "kernel_modules": false, "logo": true,
            "long_description": .null, "machine": [], "name": .string(name), "network": .null,
            "network_description": .null, "options": [:], "privileged": [], "protected": true, "rating": 6,
            "repository": "core", "schema": [], "services": [], "signed": true, "slug": .string(slug),
            "stage": "stable", "startup": "services", "state": "started", "stdin": false,
            "system_managed": false, "system_managed_config_entry": .null, "translations": [:], "uart": false,
            "udev": false, "update_available": false, "url": "https://github.com/home-assistant/addons",
            "usb": false, "version": "1.0.0", "version_latest": "1.0.0", "video": false, "watchdog": true,
            "webui": .null,
        ]
        return .object(base.merging(fields) { _, new in new })
    }

    public static let installed: [String: HADashboardValue] = [
        "core_mosquitto": details(
            slug: "core_mosquitto",
            name: "Mosquitto broker",
            description: "An Open Source MQTT broker",
            [
                "version": "6.5.1", "version_latest": "6.5.2", "update_available": true, "auth_api": true,
                "long_description": """
                # Home Assistant App: Mosquitto broker

                MQTT broker for Home Assistant.

                - Connect your MQTT devices
                - Works with the MQTT integration
                """,
            ]
        ),
        "core_configurator": details(
            slug: "core_configurator",
            name: "File editor",
            description: "Simple browser-based file editor for Home Assistant",
            [
                "version": "5.8.0", "version_latest": "5.8.0", "ingress": true, "ingress_panel": true,
                "homeassistant_api": true, "state": "stopped", "boot": "manual",
                "ingress_entry": "/api/hassio_ingress/abc", "ingress_url": "/api/hassio_ingress/abc/",
            ]
        ),
        "a0d7b954_ssh": details(
            slug: "a0d7b954_ssh",
            name: "Advanced SSH & Web Terminal",
            description: "A supercharged SSH & Web Terminal access to your Home Assistant instance",
            [
                "version": "21.0.3", "version_latest": "21.0.3", "repository": "a0d7b954", "ingress": true,
                "hassio_api": true, "hassio_role": "manager", "docker_api": true, "host_network": true,
                "full_access": true, "host_pid": true, "protected": false, "rating": 2, "apparmor": "disable",
                "stage": "experimental", "homeassistant_api": true, "signed": false,
                "url": "https://github.com/hassio-addons/addon-ssh",
            ]
        ),
        "local_legacy": details(
            slug: "local_legacy",
            name: "Legacy bridge [deprecated]",
            description: "Bridges an old protocol",
            [
                "version": "0.3.0", "version_latest": "0.3.0", "repository": "local", "build": true,
                "stage": "deprecated", "state": "error", "icon": false, "logo": false, "changelog": false,
                "documentation": false, "rating": 4, "signed": false, "webui": "http://[HOST]:8099/",
                "startup": "once",
            ]
        ),
    ]
}
