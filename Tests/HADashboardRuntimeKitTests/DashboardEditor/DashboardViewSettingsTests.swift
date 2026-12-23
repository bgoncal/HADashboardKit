import HADashboardKit
import HADashboardRuntimeKit
import Testing

struct DashboardViewSettingsTests {
    @Test func aViewSavedAsItWasReadIsTheSame() {
        let views: [HADashboardValue] = [
            ["title": "A", "path": "a", "max_columns": 3, "sections": [["cards": []]], "custom": ["x": 1]],
            ["panel": true, "cards": [["type": "map"]]],
            ["type": "custom:grid-layout", "layout": ["a": 1], "cards": []],
            ["strategy": ["type": "area", "area": "kitchen"], "title": "Kitchen"],
            [:],
        ]
        for view in views {
            #expect(DashboardViewSettings.saved(view, original: view) == view)
        }
    }

    @Test func aNewViewIsOneOfSectionsWithRoomForACard() {
        let new = DashboardViewSettings.new.merging(["title": "Attic"])
        #expect(DashboardViewSettings.saved(new, original: nil)
            == ["type": "sections", "title": "Attic", "sections": [["type": "grid", "cards": []]]])
        #expect(DashboardViewSettings.saved(["type": "panel", "title": "Attic"], original: nil)
            == ["type": "panel", "title": "Attic", "cards": []])
    }

    @Test func anEmptyViewOfAnotherLayoutStartsWithTheListItDraws() {
        let original: HADashboardValue = ["title": "A", "cards": [], "keep": 1]
        #expect(DashboardViewSettings.saved(original.merging(["type": "sections"]), original: original)
            == ["type": "sections", "title": "A", "sections": [["type": "grid", "cards": []]], "keep": 1])
    }

    @Test func aLayoutIsNamedAsItIsWritten() {
        #expect(DashboardViewSettings.typeName(of: ["type": "custom:grid-layout"]) == "custom:grid-layout")
        #expect(DashboardViewSettings.typeName(of: ["panel": true]) == "panel")
        #expect(DashboardViewSettings.typeName(of: ["sections": []]) == "sections")
        #expect(DashboardViewSettings.typeName(of: ["cards": []]) == "masonry")
        #expect(DashboardViewSettings.typeName(of: DashboardViewSettings.new) == "sections")
    }

    /// `card_to_section_convert` and `section_to_card_not_supported`.
    @Test func aViewWithContentKeepsItsKindOfLayout() {
        func problem(_ type: HADashboardValue, _ original: HADashboardValue?) -> DashboardViewSettings.LayoutProblem? {
            DashboardViewSettings.layoutProblem((original ?? [:]).merging(["type": type]), original: original)
        }
        let sections: HADashboardValue = ["type": "sections", "sections": [["cards": []]]]
        #expect(problem("panel", sections) == .notSupported)
        #expect(problem("sections", sections) == nil)
        let cards: HADashboardValue = ["cards": [["type": "map"]]]
        #expect(problem("sections", cards) == .convertible)
        #expect(problem("sidebar", cards) == nil)
        #expect(problem("sections", ["cards": []]) == nil)
        #expect(problem("masonry", nil) == nil)
        #expect(problem("sections", ["strategy": ["type": "area"]]) == nil)
    }

    @Test func aConvertedViewKeepsItsCardsToBeMoved() {
        #expect(DashboardViewSettings.converted([
            "title": "A", "path": "a", "panel": true, "cards": [["type": "map"]], "keep": 1,
        ]) == [
            "type": "sections", "title": "A", "cards": [["type": "map"]], "keep": 1,
            "sections": [["type": "grid", "cards": []]],
        ])
    }

    @Test func aViewIsHiddenFromSomebodyByNamingTheOthers() {
        let view: HADashboardValue = ["title": "One", "mystery": .null]
        #expect(DashboardViewSettings.isVisible(view, to: "anna"))
        let hidden = DashboardViewSettings.setting(view, isVisible: false, to: "anna", users: ["anna", "ben"])
        #expect(hidden == ["title": "One", "mystery": .null, "visible": [["user": "ben"]]])
        #expect(!DashboardViewSettings.isVisible(hidden, to: "anna"))
        #expect(DashboardViewSettings.isVisible(hidden, to: "ben"))
        let shown = DashboardViewSettings.setting(hidden, isVisible: true, to: "anna", users: ["anna", "ben"])
        #expect(shown["visible"] == [["user": "ben"], ["user": "anna"]])

        let nobody: HADashboardValue = ["visible": false]
        #expect(!DashboardViewSettings.isVisible(nobody, to: "anna"))
        #expect(DashboardViewSettings.setting(nobody, isVisible: true, to: "anna", users: ["anna", "ben"])
            == ["visible": [["user": "anna"]]])
    }

    @Test func anAddressIsChecked() {
        for path in [nil, "", "my-view_2", "Kitchen"] {
            #expect(DashboardViewSettings.pathProblem(path) == nil)
        }
        #expect(DashboardViewSettings.pathProblem("a b") == .invalid)
        #expect(DashboardViewSettings.pathProblem("é") == .invalid)
        #expect(DashboardViewSettings.pathProblem("12") == .number)
    }

    @Test func anAddressFollowsTheTitleUntilItIsWritten() {
        #expect(DashboardViewSettings.path(forTitle: "Living Room") == "living-room")
        #expect(DashboardViewSettings.path(forTitle: "12") == "view-12")
        #expect(DashboardViewSettings.path(forTitle: "") == "")
        let first = DashboardViewSettings.suggestingPath(["title": "A"], before: [:])
        #expect(first == ["title": "A", "path": "a"])
        #expect(DashboardViewSettings.suggestingPath(first.merging(["title": "A b"]), before: first)["path"] == "a-b")
        #expect(DashboardViewSettings.suggestingPath(["path": "a"], before: first) == [:])
        let own: HADashboardValue = ["title": "A", "path": "mine"]
        #expect(DashboardViewSettings.suggestingPath(own.merging(["title": "B"]), before: own)["path"] == "mine")
        #expect(DashboardViewSettings.suggestingPath(first.merging(["path": "x"]), before: first)["path"] == "x")
    }

    /// `hui-view-background-editor`.
    @Test func aBackgroundIsShownWithWhatItLeavesOut() {
        let css = DashboardViewSettings.background("center / cover no-repeat url('/local/a.png') fixed")
        #expect(css["image"] == ["media_content_id": "/local/a.png"])
        #expect(css["opacity"] == 33)
        let own = DashboardViewSettings.background(["image": "/local/b.png", "opacity": 50])
        #expect(own["image"] == ["media_content_id": "/local/b.png"])
        #expect(own["opacity"] == 50 && own["size"] == "cover" && own["repeat"] == "no-repeat")
        #expect(DashboardViewSettings.background(nil)["image"] == nil)
    }

    @Test func theTitleOfASectionIsEditedAsTheHeadingItIsDrawnAs() throws {
        let document = DashboardDocument(raw: [
            "views": [["sections": [["title": "Kitchen", "cards": [["type": "map"]]]]]],
        ])
        let title = DashboardDocument.titlePath(ofSection: .section(0, inView: 0))
        let editable = try document.editable(at: title)
        #expect(editable.path == ["views", 0, "sections", 0, "cards", 0])
        #expect(try editable.document.value(at: editable.path) == ["type": "heading", "heading": "Kitchen"])
        let other = try document.editable(at: .view(0))
        #expect(other.document == document && other.path == .view(0))
    }
}
