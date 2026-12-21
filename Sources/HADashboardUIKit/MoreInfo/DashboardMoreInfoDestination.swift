/// A screen pushed onto an entity's details: one of the screens behind its first one, or the
/// details of another entity, which a related entity's row opens in the same sheet as the
/// frontend's dialog opens it in the same dialog (`_parentEntityIds`), with a way back.
struct DashboardMoreInfoDestination: Hashable {
    let entityId: String
    /// The screen of the entity's details; `nil` for its details themselves.
    let route: DashboardMoreInfoRoute?
}
