import Foundation

/// The installed apps and what is being installed or uninstalled, kept current by the Supervisor's
/// events as `ha-config-apps-installed.ts` does.
public struct InstalledApps: Equatable, Sendable {
    public var apps: [SupervisorApp]
    /// The installs and uninstalls that run now, by app.
    public var operations: [String: AppOperation]

    public init(apps: [SupervisorApp] = [], operations: [String: AppOperation] = [:]) {
        self.apps = apps
        self.operations = operations
    }

    /// The list as the server answers it: `/addons`, and the jobs of `/jobs/info` when they could
    /// be read (they only decorate the list).
    public init(apps: HADashboardValue, jobs: HADashboardValue?) {
        self.apps = SupervisorApp.list(from: apps)
        self.operations = [:]
        for (slug, operation) in jobs.map(AppEvent.operations(inJobs:)) ?? [:] {
            _ = apply(.job(slug: slug, operation: operation, isDone: false))
        }
    }

    /// Takes an event in (`_handleAppEvent`), and says what to ask the server for next.
    public mutating func apply(_ event: AppEvent) -> InstalledAppsEffect {
        switch event {
        case .store:
            return .reload
        case let .app(slug, update):
            apps = apps.map { $0.slug == slug ? $0.applying(update) : $0 }
            return .none
        case let .job(slug, operation, isDone):
            guard isDone else {
                let operation = AppOperation(operation)
                guard operation != .unknown, operations[slug] != operation else {
                    return .none
                }
                operations[slug] = operation
                let isListed = apps.contains { $0.slug == slug }
                return operation == .install && !isListed ? .readInstalling(slug: slug) : .none
            }
            operations[slug] = nil
            return .reload
        }
    }

    /// Lists an app whose install is still running (`_addInstallingApp`): the install can end, or
    /// the app be listed, while its info is read.
    public mutating func addInstalling(_ app: SupervisorApp) {
        guard operations[app.slug] == .install, !apps.contains(where: { $0.slug == app.slug }) else {
            return
        }
        apps.append(app)
    }

    /// The apps a search leaves, by name: the ones whose name, description or slug holds the text,
    /// whatever its case (`_getAddons`).
    public func shown(filter: String, locale: Locale = .current) -> [SupervisorApp] {
        let filter = filter.lowercased()
        let kept = filter.isEmpty ? apps : apps.filter {
            $0.name.lowercased().contains(filter) || $0.summary.lowercased().contains(filter)
                || $0.slug.lowercased().contains(filter)
        }
        return kept.sorted {
            $0.name.compare($1.name, options: [.caseInsensitive], locale: locale) == .orderedAscending
        }
    }

    /// How many of the apps have an update (`checkForAppUpdates`).
    public var updateCount: Int {
        apps.filter(\.isUpdateAvailable).count
    }
}
