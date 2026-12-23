/// The lists of favourites an entity's details keep at hand, each under the name its registry
/// entry saves it by, among the options of the entity's domain: the frontend's `FavoriteOption`.
public enum EntityFavoritesKind: String, CaseIterable, Identifiable, Sendable {
    /// The colours a light is often set to.
    case colors = "favorite_colors"
    /// The positions a cover or a valve is often sent to.
    case positions = "favorite_positions"
    /// The tilts the slats of a cover are often turned to.
    case tiltPositions = "favorite_tilt_positions"

    public var id: String { rawValue }
}
