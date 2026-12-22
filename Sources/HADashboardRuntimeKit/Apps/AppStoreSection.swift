import Foundation

/// A repository of the store with its apps, as the store's page lists it
/// (`supervisor-apps-repository`).
public struct AppStoreSection: Equatable, Sendable, Identifiable {
    public var repository: AppRepository
    /// The repository's apps, the ones a search leaves when there is one. None with a search means
    /// the section says that nothing was found in it.
    public var apps: [SupervisorApp]

    public var id: String { repository.slug }

    public init(repository: AppRepository, apps: [SupervisorApp]) {
        self.repository = repository
        self.apps = apps
    }
}
