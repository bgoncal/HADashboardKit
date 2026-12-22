import Foundation

/// The banner that tells of the new overview (`ha-panel-home`'s `_showBanner`), and what its
/// notice saves once it was read.
public enum HomeNewOverviewNotice {
    /// Whether the banner shows: the home's settings were read and do not say it was dismissed,
    /// the server is running, it was onboarded before 2026.2 (or does not say when), and it has no
    /// old overview of its own.
    ///
    /// - Parameters:
    ///   - home: What is kept under `home`; `nil` while it is not read, `null` or empty when
    ///     nothing was saved.
    ///   - onboardedVersion: `onboarded_version` of what is kept under `core`.
    ///   - panels: The sidebar's panels (`get_panels`).
    public static func shows(
        home: HADashboardValue?,
        isRunning: Bool,
        onboardedVersion: String?,
        panels: HADashboardValue?
    ) -> Bool {
        guard let home, home["welcome_banner_dismissed"]?.boolValue != true, isRunning else {
            return false
        }
        let isNewInstance = onboardedVersion.map { isAtLeast($0, major: 2026, minor: 2) } ?? false
        return !isNewInstance && !hasLegacyOverview(panels)
    }

    /// `hasLegacyOverviewPanel`: the `lovelace` panel has a configuration.
    public static func hasLegacyOverview(_ panels: HADashboardValue?) -> Bool {
        guard let config = panels?["lovelace"]?["config"] else {
            return false
        }
        switch config {
        case .null: return false
        case let .bool(value): return value
        case let .string(value): return !value.isEmpty
        default: return true
        }
    }

    /// `atLeastVersion`: a version's first two numbers against a release.
    public static func isAtLeast(_ version: String, major: Int, minor: Int) -> Bool {
        let parts = version.split(separator: ".").map { Int($0) ?? 0 }
        let versionMajor = parts.first ?? 0
        let versionMinor = parts.count > 1 ? parts[1] : 0
        return versionMajor > major || (versionMajor == major && versionMinor >= minor)
    }

    /// What is saved under `home` once the notice was read (`_learnMore`'s `dismiss`): everything
    /// that was kept, with `welcome_banner_dismissed`.
    public static func dismissed(_ home: HADashboardValue?) -> HADashboardValue {
        var saved = home?.objectValue ?? [:]
        saved["welcome_banner_dismissed"] = true
        return .object(saved)
    }
}
