import HADashboardRuntimeKit
import HAKit
import Testing

/// The favourites an entity's details keep, and what is saved when they change.
struct EntityFavoritesTests {
    private func entity(_ entityId: String, _ attributes: [String: Any]) throws -> HAEntity {
        try HAEntity(
            entityId: entityId,
            state: "on",
            lastChanged: .distantPast,
            lastUpdated: .distantPast,
            attributes: attributes,
            context: .init(id: "", userId: nil, parentId: nil)
        )
    }

    @Test func theListsAreSavedUnderTheFrontendsNames() {
        #expect(EntityFavoritesKind.allCases.map(\.rawValue) == [
            "favorite_colors", "favorite_positions", "favorite_tilt_positions",
        ])
    }

    @Test func anEntityKeepsWhatItCanBeSetTo() throws {
        let light = try entity("light.a", ["supported_color_modes": ["color_temp"]])
        let dimmable = try entity("light.b", ["supported_color_modes": ["brightness"]])
        let blind = try entity("cover.a", ["supported_features": 4 | 128])
        let shade = try entity("cover.b", ["supported_features": 4])
        let valve = try entity("valve.a", ["supported_features": 4])
        #expect(EntityFavorites.kinds(of: light) == [.colors])
        #expect(EntityFavorites.kinds(of: dimmable).isEmpty)
        #expect(EntityFavorites.kinds(of: blind) == [.positions, .tiltPositions])
        #expect(EntityFavorites.kinds(of: shade) == [.positions])
        #expect(EntityFavorites.kinds(of: valve) == [.positions])
        #expect(try EntityFavorites.kinds(of: entity("fan.a", ["supported_features": 4])).isEmpty)
    }

    @Test func favouritesOfItsOwnCanBeReset() {
        let saved: HADashboardValue = ["options": ["cover": ["favorite_tilt_positions": .array([])]]]
        let other: HADashboardValue = ["options": ["cover": ["something": 1], "light": ["favorite_colors": .array([])]]]
        #expect(EntityFavorites.hasCustomFavorites(entry: saved, domain: .cover))
        #expect(!EntityFavorites.hasCustomFavorites(entry: other, domain: .cover))
        #expect(!EntityFavorites.hasCustomFavorites(entry: nil, domain: .cover))
        #expect(EntityFavorites.resetChanges(domain: .cover) == [
            "options_domain": "cover", "options": .object([:]),
        ])
    }

    @Test func aPositionIsSavedOnceWithinItsRangeNextToTheOtherOptions() {
        let options = EntityFavorites.options(
            saving: [.number(120), .number(25), .number(100), .number(-3)],
            as: .positions,
            in: ["favorite_tilt_positions": .array([.number(10)]), "favorite_positions": .array([])]
        )
        #expect(EntityFavorites.changes(options: options, domain: .cover) == [
            "options_domain": "cover",
            "options": .object([
                "favorite_tilt_positions": .array([.number(10)]),
                "favorite_positions": .array([.number(100), .number(25), .number(0)]),
            ]),
        ])
    }

    @Test func aLightsColoursAreSavedAsTheyAreAlone() {
        let colors: [HADashboardValue] = [["color_temp_kelvin": 2700], ["hs_color": .array([.number(1), .number(2)])]]
        #expect(EntityFavorites.options(saving: colors, as: .colors, in: ["other": 1]) == [
            "favorite_colors": .array(colors),
        ])
    }

    @Test(arguments: [
        ("color_temp_kelvin", "color_temp", true), ("color_temp_kelvin", "hs", false),
        ("hs_color", "xy", true), ("rgb_color", "rgbw", true), ("hs_color", "color_temp", false),
        ("rgbw_color", "rgbw", true), ("rgbw_color", "rgbww", false), ("rgbww_color", "rgbww", true),
    ])
    func coloursAreCopiedToLightsThatHaveThem(form: String, mode: String, isPossible: Bool) throws {
        let source = try entity("light.a", ["supported_color_modes": ["rgb"]])
        let candidate = try entity("light.b", ["supported_color_modes": [mode]])
        let favorites: [EntityFavoritesKind: [HADashboardValue]] = [.colors: [.object([form: .number(1)])]]
        #expect(EntityFavorites.canCopy(favorites, from: source, to: candidate) == isPossible)
        #expect(!EntityFavorites.canCopy(favorites, from: source, to: source))
    }

    @Test func positionsAreCopiedToCoversWithTheSameControls() throws {
        let blind = try entity("cover.a", ["supported_features": 4 | 128])
        let other = try entity("cover.b", ["supported_features": 4 | 128])
        let shade = try entity("cover.c", ["supported_features": 4])
        let valve = try entity("valve.a", ["supported_features": 4])
        let favorites: [EntityFavoritesKind: [HADashboardValue]] = [.positions: [], .tiltPositions: []]
        #expect(EntityFavorites.canCopy(favorites, from: blind, to: other))
        #expect(!EntityFavorites.canCopy(favorites, from: blind, to: shade))
        #expect(EntityFavorites.canCopy([.positions: []], from: shade, to: blind))
        #expect(!EntityFavorites.canCopy([.positions: []], from: shade, to: valve))
    }
}
