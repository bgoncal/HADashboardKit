import Foundation

/// What the Apps pages read from the server or ask it to do, one case per call, as the frontend
/// does (`src/data/hassio/addon.ts`, `common.ts`, `docker.ts`, `src/data/supervisor/supervisor.ts`,
/// `store.ts`).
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

    // MARK: The store

    /// `GET /store`, without a time limit: the apps there are to install and the repositories they
    /// come from (`fetchSupervisorStore`).
    case store
    /// `POST /addons/<slug>/install`, without a time limit (`installHassioAddon`).
    case install(slug: String)

    // MARK: Repositories

    /// `GET /store/repositories`, without a time limit (`fetchStoreRepositories`).
    case repositories
    /// `POST /store/repositories` with `repository`, the address, without a time limit
    /// (`addStoreRepository`).
    case addRepository(url: String)
    /// `DELETE /store/repositories/<slug>`, without a time limit (`removeStoreRepository`).
    case removeRepository(slug: String)

    // MARK: Container registries

    /// `GET /docker/registries` (`fetchHassioDockerRegistries`).
    case registries
    /// `POST /docker/registries` with the login under the registry's host, its password included
    /// (`addHassioDockerRegistry`).
    case addRegistry(ContainerRegistryLogin)
    /// `DELETE /docker/registries/<host>` (`removeHassioDockerRegistry`).
    case removeRegistry(host: String)

    // MARK: An app

    /// `GET /addons/<slug>/info` (`fetchHassioAddonInfo`).
    case app(slug: String)
    /// `GET /addons/<slug>/stats`: what a running app uses (`fetchHassioStats`).
    case stats(slug: String)
    /// `GET /api/hassio/addons/<slug>/changelog`, as text (`fetchHassioAddonChangelog`).
    case changelog(slug: String)
    /// `GET /api/hassio/addons/<slug>/documentation`, as text (`fetchHassioAddonDocumentation`).
    case documentation(slug: String)
    /// `POST /addons/<slug>/options/validate`: whether options are valid (`validateHassioAddonOption`).
    /// With no data, asked before a start, the saved options are the ones validated; with options,
    /// asked before they are saved, those are.
    case validateOptions(slug: String, options: HADashboardValue? = nil)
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

    // MARK: An app's configuration

    /// `POST /addons/<slug>/options` with `options`: the app's own options, or `null` to put them
    /// back to their defaults.
    case setOptions(slug: String, options: HADashboardValue?)
    /// `POST /addons/<slug>/options` with `network`: the port of the host each of the app's ports
    /// is reached at (`null` for a port that is not), or `null` to put them back to their defaults.
    case setNetwork(slug: String, ports: [String: Int?]?)
    /// `POST /addons/<slug>/options` with `audio_input` and `audio_output`: the devices the app
    /// hears and plays through, `null` for the default one.
    case setAudio(slug: String, input: String?, output: String?)
    /// `GET /hardware/audio`: the audio devices there are (`fetchHassioHardwareAudio`).
    case audioHardware

    /// How the request reaches the server, with the fields the frontend sends.
    public var message: AppsServerMessage {
        switch self {
        case .apps:
            .supervisor(endpoint: "/addons", method: .get, data: nil, timeout: .serverDefault)
        case .jobs:
            .supervisor(endpoint: "/jobs/info", method: .get, data: nil, timeout: .serverDefault)
        case .reloadStore:
            .supervisor(endpoint: "/store/reload", method: .post, data: nil, timeout: .unlimited)
        case .store:
            .supervisor(endpoint: "/store", method: .get, data: nil, timeout: .unlimited)
        case let .install(slug):
            .supervisor(endpoint: "/addons/\(slug)/install", method: .post, data: nil, timeout: .unlimited)
        case .repositories:
            .supervisor(endpoint: "/store/repositories", method: .get, data: nil, timeout: .unlimited)
        case let .addRepository(url):
            .supervisor(
                endpoint: "/store/repositories",
                method: .post,
                data: ["repository": .string(url)],
                timeout: .unlimited
            )
        case let .removeRepository(slug):
            .supervisor(endpoint: "/store/repositories/\(slug)", method: .delete, data: nil, timeout: .unlimited)
        case .registries:
            .supervisor(endpoint: "/docker/registries", method: .get, data: nil, timeout: .serverDefault)
        case let .addRegistry(login):
            .supervisor(endpoint: "/docker/registries", method: .post, data: login.data, timeout: .serverDefault)
        case let .removeRegistry(host):
            .supervisor(endpoint: "/docker/registries/\(host)", method: .delete, data: nil, timeout: .serverDefault)
        case let .app(slug):
            .supervisor(endpoint: "/addons/\(slug)/info", method: .get, data: nil, timeout: .serverDefault)
        case let .stats(slug):
            .supervisor(endpoint: "/addons/\(slug)/stats", method: .get, data: nil, timeout: .serverDefault)
        case let .changelog(slug):
            .rest(path: "hassio/addons/\(slug)/changelog")
        case let .documentation(slug):
            .rest(path: "hassio/addons/\(slug)/documentation")
        case let .validateOptions(slug, options):
            .supervisor(
                endpoint: "/addons/\(slug)/options/validate",
                method: .post,
                data: options,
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
        case let .setOptions(slug, options):
            Self.options(slug, ["options": options ?? .null])
        case let .setNetwork(slug, ports):
            Self.options(slug, ["network": ports.map { ports in
                .object(ports.mapValues { $0.map { .number(Double($0)) } ?? .null })
            } ?? .null])
        case let .setAudio(slug, input, output):
            Self.options(slug, [
                "audio_input": input.map(HADashboardValue.string) ?? .null,
                "audio_output": output.map(HADashboardValue.string) ?? .null,
            ])
        case .audioHardware:
            .supervisor(endpoint: "/hardware/audio", method: .get, data: nil, timeout: .serverDefault)
        }
    }

    /// `setHassioAddonOption` with fields that may be `null`, which is said and not left out.
    private static func options(_ slug: String, _ data: [String: HADashboardValue]) -> AppsServerMessage {
        .supervisor(endpoint: "/addons/\(slug)/options", method: .post, data: .object(data), timeout: .serverDefault)
    }

    /// Whether the request changes something on the server, so is not sent again on its own.
    public var changesServer: Bool {
        switch self {
        case .apps, .jobs, .store, .app, .stats, .changelog, .documentation, .validateOptions,
             .audioHardware, .repositories, .registries:
            false
        case .addRepository, .removeRepository, .addRegistry, .removeRegistry:
            true
        case .install, .reloadStore, .start, .stop, .restart, .rebuild, .uninstall, .setOption, .setProtected,
             .setOptions, .setNetwork, .setAudio:
            true
        }
    }

    /// Whether the request deletes an app and its data, stops what is running, lowers the system's
    /// protection, throws an app's options away, or removes a repository or a registry's login: the
    /// pages ask before sending it where the frontend does.
    public var isDestructive: Bool {
        switch self {
        case .uninstall, .stop, .restart, .rebuild, .removeRepository, .removeRegistry:
            true
        case let .setProtected(_, isProtected):
            !isProtected
        case let .setOptions(_, options):
            options == nil
        case .apps, .jobs, .store, .install, .reloadStore, .app, .stats, .changelog, .documentation,
             .validateOptions, .start, .setOption, .setNetwork, .setAudio, .audioHardware,
             .repositories, .addRepository, .registries, .addRegistry:
            false
        }
    }
}
