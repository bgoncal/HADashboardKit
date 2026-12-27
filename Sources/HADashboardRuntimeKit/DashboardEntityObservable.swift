import Foundation
import HAKit

/// The live state of one entity, for a card that draws that entity and nothing else.
///
/// A dashboard shows a few dozen entities out of a few thousand. Each card observes its own, so a
/// sensor that reports every second redraws one tile rather than the whole dashboard.
@MainActor
public final class DashboardEntityObservable: ObservableObject {
    public let entityId: String
    /// `nil` while the server has no such entity.
    @Published public var entity: HAEntity?
    /// Whether the state may no longer be how things are, for a host that asks for it and hasn't been
    /// answered in a while.
    @Published public internal(set) var isStale = false

    public init(entityId: String, entity: HAEntity? = nil) {
        self.entityId = entityId
        self.entity = entity
    }
}
