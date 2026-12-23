import HADashboardKit
import HADashboardRuntimeKit
import Testing

struct DashboardViewDraftTests {
    @Test func aViewSavedAsItWasReadIsTheSame() {
        let views: [HADashboardValue] = [
            ["title": "A", "path": "a", "max_columns": 3, "sections": [["cards": []]], "custom": ["x": .null]],
            ["panel": true, "cards": [["type": "map"]]],
            ["type": "custom:grid-layout", "layout": ["a": 1], "cards": []],
            ["strategy": ["type": "area", "area": "kitchen"], "title": "Kitchen"],
            [:],
        ]
        for view in views {
            #expect(DashboardViewDraft(view: view).value == view)
        }
    }

    @Test func aNewViewIsOneOfSectionsWithRoomForACard() {
        var draft = DashboardViewDraft()
        draft.title = "Attic"
        #expect(draft.value == ["type": "sections", "title": "Attic", "sections": [["type": "grid", "cards": []]]])
        draft.type = .panel
        #expect(draft.value == ["type": "panel", "title": "Attic", "cards": []])
    }

    @Test func onlyWhatChangedIsWritten() {
        var draft = DashboardViewDraft(view: ["title": "A", "icon": "mdi:sofa", "subview": true, "keep": 1])
        draft.icon = nil
        draft.isSubview = false
        draft.maxColumns = 2
        #expect(draft.value == ["title": "A", "max_columns": 2, "keep": 1])
    }

    /// `section_to_card_not_supported`.
    @Test func aViewWithContentKeepsItsKindOfLayout() {
        #expect(DashboardViewDraft(view: ["sections": [["cards": []]]]).typeChoices == [.sections])
        #expect(DashboardViewDraft(view: ["cards": [["type": "map"]]]).typeChoices == [.masonry, .sidebar, .panel])
        #expect(DashboardViewDraft(view: ["cards": []]).typeChoices == [.sections, .masonry, .sidebar, .panel])
        #expect(DashboardViewDraft(view: ["type": "custom:grid-layout"]).typeChoices.isEmpty)
        #expect(DashboardViewDraft().typeChoices == [.sections, .masonry, .sidebar, .panel])
    }

    @Test func leavingThePanelLayoutDropsItsOldSpelling() {
        var draft = DashboardViewDraft(view: ["panel": true, "cards": [["type": "map"]]])
        draft.type = .masonry
        #expect(draft.value == ["type": "masonry", "cards": [["type": "map"]]])
    }

    @Test func anAddressIsCheckedAndSuggested() {
        var draft = DashboardViewDraft()
        #expect(draft.pathProblem == nil)
        for (path, problem) in [("a b", DashboardViewDraft.PathProblem.invalid), ("é", .invalid), ("12", .number)] {
            draft.path = path
            #expect(draft.pathProblem == problem)
        }
        draft.path = "my-view_2"
        #expect(draft.pathProblem == nil)
        #expect(DashboardViewDraft.path(forTitle: "Living Room") == "living-room")
        #expect(DashboardViewDraft.path(forTitle: "12") == "view-12")
        #expect(DashboardViewDraft.path(forTitle: "") == "")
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
