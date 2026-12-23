import HADashboardRuntimeKit
import Testing

struct DashboardEditMenuTests {
    @Test func aCardOfASectionOffersEverythingButItsColumn() {
        #expect(DashboardEditMenu.card(in: .section, index: 1, count: 3, canPaste: true) == [
            .edit, .moveToView, .moveBack, .moveForward, .changePosition, .duplicate, .copy, .cut, .paste, .delete,
        ])
        #expect(DashboardEditMenu.card(in: .sidebarView, index: 0, count: 1, canPaste: false) == [
            .edit, .moveToView, .changeColumn, .duplicate, .copy, .cut, .delete,
        ])
    }

    @Test func stepsStopAtTheEndsOfTheList() {
        let first = DashboardEditMenu.card(in: .column, index: 0, count: 2, canPaste: false)
        #expect(!first.contains(.moveBack) && first.contains(.moveForward))
        let last = DashboardEditMenu.section(index: 1, count: 2, canPaste: false)
        #expect(last.contains(.moveBack) && !last.contains(.moveForward))
    }

    @Test func aSectionMadeByAStrategyCanBeWrittenOut() {
        #expect(DashboardEditMenu.section(index: 0, count: 1, canPaste: false, isAutomatic: true) == [
            .edit, .moveToView, .convertToManual, .duplicate, .copy, .cut, .delete,
        ])
        #expect(DashboardEditMenu.section(index: 0, count: 1, canPaste: true) == [
            .edit, .moveToView, .duplicate, .copy, .cut, .paste, .delete,
        ])
    }

    /// `noDuplicate`, `noMove` and `noEdit` of `hui-card-edit-mode`.
    @Test func theCardsOfAHeaderAPanelAndTheImportedOnesOfferLess() {
        for place in [DashboardEditPlace.header, .footer] {
            #expect(DashboardEditMenu.card(in: place, index: nil, count: 1, canPaste: true)
                == [.edit, .copy, .cut, .delete])
        }
        #expect(DashboardEditMenu.card(in: .imported, index: 0, count: 2, canPaste: true)
            == [.moveToView, .copy, .cut, .delete])
        #expect(DashboardEditMenu.card(in: .panel, index: 0, count: 2, canPaste: true)
            == [.edit, .moveToView, .duplicate, .copy, .cut, .paste, .delete])
    }

    @Test func badgesHaveNothingToPaste() {
        #expect(DashboardEditMenu.badge(index: 0, count: 1) == [.edit, .duplicate, .copy, .cut, .delete])
    }
}
