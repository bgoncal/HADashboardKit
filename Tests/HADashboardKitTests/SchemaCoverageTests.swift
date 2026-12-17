import Foundation
@testable import HADashboardKit
import Testing

/// The model reads everything a dashboard's configuration can hold, by the frontend's own list
/// of it: `Fixtures/frontend-schema.json`, which `Scripts/frontend_schema.py` reads out of a
/// frontend checkout.
///
/// Run the script against a newer frontend and these tests name what that release added: a type
/// with no model, an interface no file reads, an option a file does not read.
struct SchemaCoverageTests {
    private static let schema = FrontendSchema.current
    private static let models = SchemaModels.current

    /// A configuration with what the types that need something to exist need, so a type that
    /// reads as unknown is one with no model rather than one missing its entity.
    private static func configuration(type: String) -> HADashboardValue {
        [
            "type": .string(type),
            "entity": "light.ceiling",
            "entities": ["light.ceiling"],
            "area": "kitchen",
            "attribute": "brightness",
            "name": "Name",
            "text": "Text",
            "title": "Title",
            "content": "Content",
            "url": "https://www.home-assistant.io",
            "image": "/local/picture.png",
            "action": "light.turn_on",
            "error": "Broken",
            "card": ["type": "tile", "entity": "light.ceiling"],
            "cards": [["type": "tile", "entity": "light.ceiling"]],
            "row": ["entity": "light.ceiling"],
            "conditions": [["condition": "state", "entity": "light.ceiling", "state": "on"]],
            "elements": [],
        ]
    }

    // MARK: - Types

    /// `section` is in the frontend's list of cards and has no card behind it.
    @Test(arguments: schema.types["card", default: []].filter { $0 != "section" })
    func everyCardTypeHasAModel(type: String) {
        #expect(HADashboardParser.card(from: Self.configuration(type: type)).content != .unknown)
    }

    @Test(arguments: schema.types["badge", default: []])
    func everyBadgeTypeHasAModel(type: String) {
        #expect(HADashboardBadge(value: Self.configuration(type: type), index: 0).content != .unknown)
    }

    @Test(arguments: schema.types["heading-badge", default: []])
    func everyHeadingBadgeTypeHasAModel(type: String) {
        #expect(HADashboardHeadingBadge(value: Self.configuration(type: type)).content != .unknown)
    }

    @Test(arguments: schema.types["feature", default: []])
    func everyFeatureTypeHasAModel(type: String) {
        #expect(HADashboardCardFeature(type: type).kind != .unknown(type))
    }

    @Test(arguments: schema.types["row", default: []])
    func everyRowTypeHasAModel(type: String) {
        #expect(HADashboardRow(value: Self.configuration(type: type), index: 0).content != .unknown)
    }

    @Test(arguments: schema.types["element", default: []])
    func everyElementTypeHasAModel(type: String) {
        #expect(HADashboardElement(value: Self.configuration(type: type), index: 0).kind != .unknown(type))
    }

    @Test(arguments: schema.types["header-footer", default: []])
    func everyHeaderAndFooterTypeHasAModel(type: String) {
        #expect(HADashboardHeaderFooter(value: Self.configuration(type: type)) != .unknown(type))
    }

    @Test(arguments: schema.types["view", default: []])
    func everyViewTypeHasAModel(type: String) {
        #expect(HADashboardParser.view(from: ["type": .string(type)]).type != .unknown)
    }

    @Test func theSchemaListsTheTypesOfEverythingADashboardHolds() {
        let kinds = ["badge", "card", "element", "feature", "header-footer", "heading-badge", "row", "section", "view"]
        #expect(Self.schema.types.keys.sorted() == kinds)
        #expect(Self.schema.types.values.allSatisfy { !$0.isEmpty })
        // Sections have one type and the model keeps it as written.
        #expect(Self.schema.types["section"] == ["grid"])
    }

    // MARK: - Options

    @Test(arguments: schema.interfaces.keys.sorted())
    func everyOptionOfAnInterfaceIsRead(interface: String) throws {
        let files = try #require(
            Self.models.models[interface],
            "\(interface) has no model: add it to schema-models.json with the files that read it"
        )
        let text = files.compactMap(SchemaFixture.source).joined(separator: "\n")
        let options = Self.models.ownOptionsOnly[interface] == nil
            ? Self.schema.options(of: interface)
            : Self.schema.ownOptions(of: interface)
        let unread = options
            .filter { Self.models.ignoredOptions[$0] == nil && !text.contains("\"\($0)\"") }
            .sorted()
        #expect(unread.isEmpty, "\(interface): \(files.joined(separator: ", ")) do not read \(unread)")
    }

    @Test func theListOfModelsNamesOnlyWhatExists() {
        for (interface, files) in Self.models.models.sorted(by: { $0.key < $1.key }) {
            #expect(Self.schema.interfaces[interface] != nil, "\(interface) is not in the schema any more")
            #expect(!files.isEmpty, "\(interface) names no file")
            for file in files {
                #expect(SchemaFixture.source(file) != nil, "\(interface) names \(file), which is not a file")
            }
        }
        for interface in Self.models.ownOptionsOnly.keys {
            #expect(Self.models.models[interface] != nil, "\(interface) is held to its own options and has no model")
        }
    }
}
