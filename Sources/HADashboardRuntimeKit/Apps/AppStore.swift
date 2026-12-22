import Foundation

/// The app store: the apps there are to install and the repositories they come from
/// (`SupervisorStore`), listed as `ha-config-apps-available.ts` lists them.
public struct AppStore: Equatable, Sendable {
    public var apps: [SupervisorApp]
    public var repositories: [AppRepository]

    public init(apps: [SupervisorApp] = [], repositories: [AppRepository] = []) {
        self.apps = apps
        self.repositories = repositories
    }

    /// The store of an answer to `/store`.
    public init(value: HADashboardValue) {
        self.apps = SupervisorApp.list(from: value)
        self.repositories = (value["repositories"]?.arrayValue ?? []).map(AppRepository.init(value:))
    }

    /// The repositories in the store's order (`sortRepos`): the local one, the core one, then the
    /// others by name whatever its case.
    public var sortedRepositories: [AppRepository] {
        func rank(_ repository: AppRepository) -> Int {
            switch repository.slug {
            case "local": 0
            case "core": 1
            default: 2
            }
        }
        return repositories.sorted {
            rank($0) != rank($1) ? rank($0) < rank($1) : $0.name.uppercased() < $1.name.uppercased()
        }
    }

    /// The repositories that have apps, each with its apps by name; with a search, each with the
    /// apps whose name, description or slug holds the text, whatever its case or accents.
    ///
    /// The frontend's search is a fuzzy one (Fuse, at a threshold of 0.2); this one finds what
    /// holds the text as written.
    public func sections(filter: String, locale: Locale = .current) -> [AppStoreSection] {
        let filter = filter.trimmingCharacters(in: .whitespaces)
        return sortedRepositories.compactMap { repository in
            let own = apps.filter { $0.repository == repository.slug }
            guard !own.isEmpty else {
                return nil
            }
            let kept = filter.isEmpty ? own : own.filter { app in
                [app.name, app.summary, app.slug].contains {
                    $0.range(of: filter, options: [.caseInsensitive, .diacriticInsensitive], locale: locale) != nil
                }
            }
            return AppStoreSection(repository: repository, apps: kept.sorted {
                $0.name.compare($1.name, options: [.caseInsensitive], locale: locale) == .orderedAscending
            })
        }
    }
}
