import Foundation

/// An event of the Supervisor that changes what the Apps pages show (`SupervisorAppEvent`,
/// `parseSupervisorAppEvent` in `src/data/supervisor/supervisor.ts`).
public enum AppEvent: Equatable, Sendable {
    /// The store was reloaded, which can change the latest version of any app.
    case store
    /// Fields of an app's info changed.
    case app(slug: String, update: [String: HADashboardValue])
    /// A job of the app manager (`install`, `uninstall`, `update`, `rebuild`, `restore`) started or
    /// ended for an app.
    case job(slug: String, operation: String, isDone: Bool)

    /// The settings in the Supervisor's "app" status that an app's info has too
    /// (`APP_SETTINGS_KEYS`).
    static let settingsKeys = [
        "version_latest", "update_available", "boot", "watchdog", "ingress_panel", "protected", "auto_update",
    ]

    /// The event a message of `supervisor/subscribe` is, `nil` when it changes nothing of an app.
    public init?(value: HADashboardValue) {
        let event = value["event"]?.stringValue
        switch event {
        case "addon", "app":
            guard let slug = value["slug"]?.stringValue else {
                return nil
            }
            var update: [String: HADashboardValue] = [:]
            // The app info never reports "stopping": the app runs until it stops.
            if let state = value["state"]?.stringValue, state != "stopping" {
                update["state"] = .string(state)
            }
            let version = value["version"]?.stringValue
            // The version is null while the app is not installed.
            if event == "app" {
                update["version"] = version.map(HADashboardValue.string) ?? .null
            }
            // The status has no settings while the app is not installed.
            if let version, !version.isEmpty {
                for key in Self.settingsKeys {
                    if let setting = value.objectValue?[key] {
                        update[key] = setting
                    }
                }
            }
            self = .app(slug: slug, update: update)
        case "store_reloaded":
            self = .store
        case "job":
            // Only manager jobs count; the first event of a job comes before its reference is set.
            guard let job = value["data"], let reference = job["reference"]?.stringValue, !reference.isEmpty,
                  let operation = Self.managerOperation(job["name"]?.stringValue) else {
                return nil
            }
            self = .job(slug: reference, operation: operation, isDone: job["done"]?.boolValue == true)
        default:
            return nil
        }
    }

    /// What a job of the app manager does, from its name; older Supervisors name the jobs
    /// `addon_manager_*` (`appManagerOperation`). `nil` for any other job.
    static func managerOperation(_ jobName: String?) -> String? {
        guard let jobName else {
            return nil
        }
        for prefix in ["addon_manager_", "app_manager_"] where jobName.hasPrefix(prefix) {
            let operation = String(jobName.dropFirst(prefix.count))
            let isWord = operation.unicodeScalars.allSatisfy {
                CharacterSet.alphanumerics.contains($0) || $0 == "_"
            }
            return !operation.isEmpty && isWord ? operation : nil
        }
        return nil
    }

    /// The app manager's operations that run now, by app (`fetchAppOperations`), from the answer
    /// of ``AppsServerRequest/jobs``.
    public static func operations(inJobs value: HADashboardValue) -> [String: String] {
        var operations: [String: String] = [:]
        func add(_ jobs: [HADashboardValue]) {
            for job in jobs {
                if let operation = managerOperation(job["name"]?.stringValue),
                   let reference = job["reference"]?.stringValue, !reference.isEmpty, job["done"]?.boolValue != true {
                    operations[reference] = operation
                }
                add(job["child_jobs"]?.arrayValue ?? [])
            }
        }
        add(value["jobs"]?.arrayValue ?? [])
        return operations
    }
}
