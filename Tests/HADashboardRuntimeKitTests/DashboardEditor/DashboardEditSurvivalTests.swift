import Foundation
import HADashboardKit
import HADashboardRuntimeKit
import Testing

/// `lovelace/config/save` replaces the whole dashboard, so an edit may change what it is about and
/// nothing else, whatever the rest holds. Tried on whole configurations, and compared with the JSON
/// they were read from rather than with the kit's own values.
@Suite("Dashboard editor: nothing else changes")
struct DashboardEditSurvivalTests {
    private func plain(_ document: DashboardDocument) -> NSDictionary? {
        document.raw.anyValue as? NSDictionary
    }

    /// Every address in a configuration that holds a view, a section, a card or a badge.
    private func items(in document: DashboardDocument) -> [DashboardConfigPath] {
        var result: [DashboardConfigPath] = []
        func walk(_ value: HADashboardValue, _ path: DashboardConfigPath) {
            guard let object = value.objectValue, object["strategy"] == nil else {
                return
            }
            for key in ["views", "sections", "cards", "badges"] {
                for (index, item) in (object[key]?.arrayValue ?? []).enumerated() {
                    let child = path.appending([.key(key), .index(index)])
                    result.append(child)
                    walk(item, child)
                }
            }
            for key in ["header", "footer", "sidebar", "card"] {
                guard let child = object[key], child.objectValue != nil else {
                    continue
                }
                let childPath = path.appending(.key(key))
                if key == "card" {
                    result.append(childPath)
                }
                walk(child, childPath)
            }
        }
        walk(document.raw, .root)
        return result
    }

    @Test(arguments: DashboardEditorFixtures.allCases)
    func readingAndWritingKeepsEverything(fixture: DashboardEditorFixtures) throws {
        #expect(try plain(fixture.document) == fixture.json as? NSDictionary)
        let written = try JSONSerialization.data(withJSONObject: fixture.document.raw.anyValue)
        #expect(try JSONSerialization.jsonObject(with: written) as? NSDictionary == fixture.json as? NSDictionary)
    }

    @Test(arguments: DashboardEditorFixtures.allCases)
    func anEditAndItsOppositeLeaveTheConfigurationAsItWas(fixture: DashboardEditorFixtures) throws {
        let document = try fixture.document
        let items = items(in: document)
        #expect(items.count > 20)
        for path in items {
            let value = try #require(try document.value(at: path))
            // Replaced by itself, taken out and put back.
            #expect(try document.setting(value, at: path) == document, "\(path)")
            #expect(try document.deleting(path).inserting(value, at: path) == document, "\(path)")
            guard let index = path.index else {
                continue
            }
            let next = path.parent.appending(.index(index + 1))
            // Duplicated: the copy is whole, and without it nothing has changed.
            let duplicated = try document.duplicating(path)
            #expect(try duplicated.value(at: next) == value)
            #expect(try duplicated.deleting(next) == document, "\(path)")
            // Pasted, and moved to the front and back.
            #expect(try document.pasting(["type": "x"], at: path).deleting(next) == document)
            let first = path.parent.appending(0)
            #expect(try document.moving(path, to: first).moving(first, to: path) == document, "\(path)")
        }
    }

    @Test func editingADeepCardChangesOnlyThatCard() throws {
        let document = try DashboardEditorFixtures.customCards.document
        let path: DashboardConfigPath = ["views", 0, "cards", 1, "cards", 1, "cards", 0]
        let result = try document.updating(path) { $0?.merging(["name": "Hall"]) }
        let expected = try JSONSerialization.jsonObject(
            with: JSONSerialization.data(withJSONObject: DashboardEditorFixtures.customCards.json),
            options: .mutableContainers
        ) as? NSMutableDictionary
        let card = (((expected?["views"] as? NSArray)?[0] as? NSDictionary)?["cards"] as? NSArray)?[1] as? NSDictionary
        let stack = (card?["cards"] as? NSArray)?[1] as? NSDictionary
        ((stack?["cards"] as? NSArray)?[0] as? NSMutableDictionary)?["name"] = "Hall"
        #expect(plain(result) == expected)
    }

    @Test func theTitleOfTheDashboardIsAllThatChanges() throws {
        let document = try DashboardEditorFixtures.customCards.document
        #expect(try document.settingTitle("Other").settingTitle("Our house") == document)
    }
}
