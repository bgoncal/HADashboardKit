import Foundation

/// The address the frontend itself ends on when it is given one: the spellings it redirects (a
/// router's page when none is named, the developer tools' old home, a tab of the energy
/// configuration that does not exist). An app that draws the pages natively asks this first, so
/// that `/config/lovelace`, `/config/hardware/overview` and `/developer-tools/yaml` find the page
/// their canonical address has. Pure: nothing is read but the address and, for the one rule that
/// needs them, the server's loaded integrations.
///
/// The rules, in the order the frontend applies them:
/// 1. `redirectLegacyToolsPath` of `layouts/home-assistant.ts`.
/// 2. Each router's `defaultPage`, when the address stops at the router (`hass-router-page.ts`).
/// 3. A route that is written as another's name (`customize: "dashboard"`).
/// 4. A router's `beforeRender` where it does not depend on what the server holds.
/// 5. `ha-config-energy`'s own check of its tab, and of the editor's kind and key.
///
/// The address's query and fragment are kept, as the frontend keeps `location.search`.
public enum FrontendAddressResolver {
    /// - Parameter loadedComponents: the server's loaded integrations, when they are known. The
    ///   list of all hardware is only shown on a server with a Supervisor; without it the frontend
    ///   shows the overview.
    public static func resolve(_ address: String, loadedComponents: Set<String>? = nil) -> String {
        let end = address.firstIndex { $0 == "?" || $0 == "#" } ?? address.endIndex
        var path = String(address[..<end])
        let suffix = String(address[end...])

        path = legacyTools(path)
        // A redirect can lead to a router that has a default page of its own.
        for _ in 0 ..< Self.maximumHops {
            let next = step(path, loadedComponents: loadedComponents)
            if next == path {
                break
            }
            path = next
        }
        return path + suffix
    }

    private static let maximumHops = 4

    /// `/developer-tools` moved to `/config/developer-tools`, then to `/config/tools`.
    private static func legacyTools(_ path: String) -> String {
        for old in ["/config/developer-tools", "/developer-tools"] where path.hasPrefix(old) {
            return "/config/tools" + path.dropFirst(old.count)
        }
        return path
    }

    private static func step(_ path: String, loadedComponents: Set<String>?) -> String {
        if let page = defaultPages[path] {
            return path + "/" + page
        }
        let parts = path.split(separator: "/", omittingEmptySubsequences: false).dropFirst().map(String.init)
        guard parts.first == "config", parts.count >= 2 else {
            return path
        }
        switch parts[1] {
        case "customize":
            // Removed in 2021.12: the settings' first page is drawn in its place.
            return "/config/dashboard"
        case "app" where parts.count == 3 && !parts[2].isEmpty:
            return path + "/info"
        case "tools":
            return tools(parts)
        case "hardware" where parts.count >= 3 && parts[2] == "all":
            if let loadedComponents, !loadedComponents.contains("hassio") {
                return "/config/hardware/overview"
            }
            return path
        case "energy":
            return EnergyConfigRoute.canonicalAddress(ofPath: path)
        default:
            return path
        }
    }

    /// The tools open on the YAML page when none is named, and `service` is the old name of
    /// `action`.
    private static func tools(_ parts: [String]) -> String {
        guard parts.count >= 3, !parts[2].isEmpty else {
            return "/config/tools/yaml"
        }
        guard parts[2] == "service" else {
            return "/" + parts.joined(separator: "/")
        }
        return "/" + (parts.prefix(2) + ["action"] + parts.dropFirst(3)).joined(separator: "/")
    }

    /// Every router's `defaultPage`, by the address the router is mounted at.
    public static let defaultPages: [String: String] = [
        "/config": "dashboard",
        "/config/apps": "installed",
        "/config/areas": "dashboard",
        "/config/automation": "dashboard",
        "/config/backup": "overview",
        "/config/blueprint": "dashboard",
        "/config/bluetooth": "dashboard",
        "/config/cloud": "start",
        "/config/devices": "dashboard",
        "/config/hardware": "overview",
        "/config/infrared": "dashboard",
        "/config/integrations": "dashboard",
        "/config/lorawan": "overview",
        "/config/lovelace": "dashboards",
        "/config/matter": "dashboard",
        "/config/mqtt": "dashboard",
        "/config/radio-frequency": "dashboard",
        "/config/scene": "dashboard",
        "/config/script": "dashboard",
        "/config/thread": "dashboard",
        "/config/voice-assistants": "assistants",
        "/config/zha": "dashboard",
        "/config/zwave_js": "picker",
        "/marketplace": "browse",
        "/profile": "dashboard",
    ]
}
