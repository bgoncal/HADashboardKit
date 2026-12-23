import HADashboardKit
import HADashboardRuntimeKit

/// A server that keeps one dashboard, and does as a test asks.
@MainActor
final class DashboardEditStoreFake: DashboardEditStore {
    var configuration: HADashboardValue
    var readError: Error?
    var saveError: Error?
    /// The save is done, and its answer never comes.
    var losesAnswer = false
    private(set) var isDeleted = false
    private(set) var saved: [HADashboardValue] = []
    /// Called while a save is under way.
    var whileSaving: (() -> Void)?

    init(_ configuration: HADashboardValue) {
        self.configuration = configuration
    }

    func read() async throws -> HADashboardValue {
        if let readError {
            throw readError
        }
        if isDeleted {
            throw DashboardEditStoreError.notStored
        }
        return configuration
    }

    func delete() async throws {
        if let saveError {
            throw saveError
        }
        isDeleted = true
    }

    func save(_ configuration: HADashboardValue) async throws {
        whileSaving?()
        await Task.yield()
        if let saveError {
            throw saveError
        }
        saved.append(configuration)
        self.configuration = configuration
        if losesAnswer {
            throw DashboardEditStoreError.failed("timeout")
        }
    }
}
