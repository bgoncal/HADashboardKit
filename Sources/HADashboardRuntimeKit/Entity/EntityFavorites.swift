import HAKit

/// What an entity's details keep as favourites, and what is saved when they are changed, taken
/// back to the ones the entity comes with, or given to other entities: the rules of the
/// frontend's `dialogs/more-info/favorites.ts` and of the lists it edits.
///
/// A favourite is the value its registry entry saves: a number for a position, the colour in one
/// of its forms (`{"color_temp_kelvin": 2700}`) for a colour.
public enum EntityFavorites {
    /// The lists an entity keeps: the colours of a light that has colours or whites, the positions
    /// of a cover or a valve that can be sent to one. None for any other.
    public static func kinds(of entity: HAEntity) -> [EntityFavoritesKind] {
        switch Domain(entityId: entity.entityId) {
        case .light:
            LightColorRules.supportsFavoriteColors(entity) ? [.colors] : []
        case .cover, .valve:
            [EntityFavoritesKind.positions, .tiltPositions].filter { kind in
                positionsFeature(kind, domain: Domain(entityId: entity.entityId))?.supports(entity) == true
            }
        default:
            []
        }
    }

    /// The rules of a list of positions: which attribute it is about, and what it holds when none
    /// was saved.
    public static func positionsFeature(_ kind: EntityFavoritesKind, domain: Domain?) -> FavoritePositionsFeature? {
        switch (domain, kind) {
        case (.cover, .positions): FavoritePositionsFeature(kind: .coverPositionFavorite)
        case (.cover, .tiltPositions): FavoritePositionsFeature(kind: .coverTiltFavorite)
        case (.valve, .positions): FavoritePositionsFeature(kind: .valvePositionFavorite)
        default: nil
        }
    }

    /// The options an entity's registry entry has for its domain.
    public static func options(entry: HADashboardValue?, domain: Domain) -> [String: HADashboardValue] {
        entry?["options"]?[domain.rawValue]?.objectValue ?? [:]
    }

    /// Whether the entity saves favourites of its own, which can be taken back to the ones it
    /// comes with: `hasCustomFavorites`. A list saved empty counts.
    public static func hasCustomFavorites(entry: HADashboardValue?, domain: Domain) -> Bool {
        let options = options(entry: entry, domain: domain)
        return EntityFavoritesKind.allCases.contains { options[$0.rawValue].map { $0 != .null } ?? false }
    }

    /// The domain's options once a list is changed: a light's are the list alone, as the frontend
    /// writes them; a cover's and a valve's keep what else they had. Positions are kept within 0
    /// and 100, each once.
    public static func options(
        saving favorites: [HADashboardValue],
        as kind: EntityFavoritesKind,
        in options: [String: HADashboardValue]
    ) -> [String: HADashboardValue] {
        if kind == .colors {
            return [kind.rawValue: .array(favorites)]
        }
        var options = options
        options[kind.rawValue] = .array(normalized(favorites, kind: kind))
        return options
    }

    /// The favourites as they are saved and shown.
    public static func normalized(_ favorites: [HADashboardValue], kind: EntityFavoritesKind) -> [HADashboardValue] {
        guard kind != .colors else {
            return favorites
        }
        return FavoritePositionsFeature.normalized(favorites.map { $0.doubleValue ?? .nan })
            .map(HADashboardValue.number)
    }

    /// What the registry entry is updated with to have the domain's options be these.
    public static func changes(
        options: [String: HADashboardValue],
        domain: Domain
    ) -> [String: HADashboardValue] {
        ["options_domain": .string(domain.rawValue), "options": .object(options)]
    }

    /// What the registry entry is updated with to go back to the favourites the entity comes with:
    /// options with none, as the frontend sends them.
    public static func resetChanges(domain: Domain) -> [String: HADashboardValue] {
        changes(options: [:], domain: domain)
    }

    /// Whether another entity can be given an entity's favourites: one of its domain which can do
    /// each thing the favourites ask for.
    public static func canCopy(
        _ favorites: [EntityFavoritesKind: [HADashboardValue]],
        from source: HAEntity,
        to candidate: HAEntity
    ) -> Bool {
        guard candidate.entityId != source.entityId, candidate.domain == source.domain else {
            return false
        }
        guard let colors = favorites[.colors] else {
            return Set(kinds(of: source)).isSubset(of: kinds(of: candidate))
        }
        let modes = LightColorMode.modes(from: candidate.attributes.dictionary["supported_color_modes"])
        return colors.allSatisfy { color in
            let forms = color.objectValue ?? [:]
            if forms["color_temp_kelvin"] != nil {
                return modes.contains(.colorTemperature)
            }
            if forms["hs_color"] != nil || forms["rgb_color"] != nil {
                return modes.supportColor
            }
            if forms["rgbw_color"] != nil {
                return modes.contains(.rgbw)
            }
            return forms["rgbww_color"] != nil && modes.contains(.rgbww)
        }
    }
}
