import Foundation

/// Where Home Assistant's documentation is for a server's version (`documentationUrlForVersion`):
/// the release candidate's site for a beta, the next release's for a development version.
public enum DocumentationAddress {
    public static func url(version: String?, path: String) -> String {
        let version = version ?? ""
        let site = version.contains("b") ? "rc" : version.contains("dev") ? "next" : "www"
        return "https://\(site).home-assistant.io\(path)"
    }
}
