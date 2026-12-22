import Foundation

/// What the Apps pages read from the server or ask it to do, one case per call, as the frontend
/// does (`src/data/hassio/addon.ts`, `common.ts`, `src/data/supervisor/supervisor.ts`).
///
/// A request is the WebSocket command `supervisor/api` with an endpoint of the Supervisor, or a
/// call to the server's REST API that passes one on (``message``).
public enum AppsServerRequest: Equatable, Sendable {
    // MARK: Installed apps

    /// `GET /addons`: the installed apps (`fetchHassioAddonsInfo`).
    case apps
    /// `GET /jobs/info`: the Supervisor's jobs, for the installs and uninstalls that run now
    /// (`fetchAppOperations`).
    case jobs
    /// `POST /store/reload`, without a time limit: looks for new versions (`reloadHassioAddons`).
    case reloadStore

    // MARK: An app

    /// `GET /addons/<slug>/info` (`fetchHassioAddonInfo`).
    case app(slug: String)
    /// `GET /addons/<slug>/stats`: what a running app uses (`fetchHassioStats`).
    case stats(slug: String)
    /// `GET /api/hassio/addons/<slug>/changelog`, as text (`fetchHassioAddonChangelog`).
    case changelog(slug: String)
    /// `POST /addons/<slug>/options/validate` with no data: whether the saved options are valid,
    /// asked before a start (`validateHassioAddonOption`).
    case validateOptions(slug: String)
    /// `POST /addons/<slug>/start`, without a time limit.
    case start(slug: String)
    /// `POST /addons/<slug>/stop`, without a time limit.
    case stop(slug: String)
    /// `POST /addons/<slug>/restart`, without a time limit.
    case restart(slug: String)
    /// `POST /addons/<slug>/rebuild`, without a time limit: builds a local app's image again.
    case rebuild(slug: String)
    /// `POST /addons/<slug>/uninstall` with `remove_config`, without a time limit.
    case uninstall(slug: String, removesConfiguration: Bool)
    /// `POST /addons/<slug>/options` with the one setting that changes (`setHassioAddonOption`).
    case setOption(slug: String, AppOptionChange)
    /// `POST /addons/<slug>/security` with `protected` (`setHassioAddonSecurity`).
    case setProtected(slug: String, Bool)

    /// How the request reaches the server, with the fields the frontend sends.
    public var message: AppsServerMessage {
        switch self {
        case .apps:
            .supervisor(endpoint: "/addons", method: .get, data: nil, timeout: .serverDefault)
        case .jobs:
            .supervisor(endpoint: "/jobs/info", method: .get, data: nil, timeout: .serverDefault)
        case .reloadStore:
            .supervisor(endpoint: "/store/reload", method: .post, data: nil, timeout: .unlimited)
        case let .app(slug):
            .supervisor(endpoint: "/addons/\(slug)/info", method: .get, data: nil, timeout: .serverDefault)
        case let .stats(slug):
            .supervisor(endpoint: "/addons/\(slug)/stats", method: .get, data: nil, timeout: .serverDefault)
        case let .changelog(slug):
            .rest(path: "hassio/addons/\(slug)/changelog")
        case let .validateOptions(slug):
            .supervisor(
                endpoint: "/addons/\(slug)/options/validate",
                method: .post,
                data: nil,
                timeout: .serverDefault
            )
        case let .start(slug):
            .supervisor(endpoint: "/addons/\(slug)/start", method: .post, data: nil, timeout: .unlimited)
        case let .stop(slug):
            .supervisor(endpoint: "/addons/\(slug)/stop", method: .post, data: nil, timeout: .unlimited)
        case let .restart(slug):
            .supervisor(endpoint: "/addons/\(slug)/restart", method: .post, data: nil, timeout: .unlimited)
        case let .rebuild(slug):
            .supervisor(endpoint: "/addons/\(slug)/rebuild", method: .post, data: nil, timeout: .unlimited)
        case let .uninstall(slug, removesConfiguration):
            .supervisor(
                endpoint: "/addons/\(slug)/uninstall",
                method: .post,
                data: ["remove_config": .bool(removesConfiguration)],
                timeout: .unlimited
            )
        case let .setOption(slug, change):
            .supervisor(endpoint: "/addons/\(slug)/options", method: .post, data: change.data, timeout: .serverDefault)
        case let .setProtected(slug, isProtected):
            .supervisor(
                endpoint: "/addons/\(slug)/security",
                method: .post,
                data: ["protected": .bool(isProtected)],
                timeout: .serverDefault
            )
        }
    }

    /// Whether the request changes something on the server, so is not sent again on its own.
    public var changesServer: Bool {
        switch self {
        case .apps, .jobs, .app, .stats, .changelog, .validateOptions:
            false
        case .reloadStore, .start, .stop, .restart, .rebuild, .uninstall, .setOption, .setProtected:
            true
        }
    }

    /// Whether the request deletes an app and its data, stops what is running, or lowers the
    /// system's protection: the pages ask before sending it where the frontend does.
    public var isDestructive: Bool {
        switch self {
        case .uninstall, .stop, .restart, .rebuild:
            true
        case let .setProtected(_, isProtected):
            !isProtected
        case .apps, .jobs, .reloadStore, .app, .stats, .changelog, .validateOptions, .start, .setOption:
            false
        }
    }
}
