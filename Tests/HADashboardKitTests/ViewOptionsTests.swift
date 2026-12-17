import HADashboardKit
import Testing

/// What a dashboard, a view and a section say about themselves, apart from what they hold.
struct ViewOptionsTests {
    @Test func aBackgroundIsCSSOrAPictureWithHowItIsLaidOut() throws {
        let dashboard = try HADashboardParser.dashboard(yaml: """
        background: center / cover no-repeat url("/local/wall.png") fixed
        views:
          - title: Home
            background:
              image: /local/view.png
              opacity: 40
              size: cover
              alignment: top left
              repeat: no-repeat
              attachment: fixed
          - title: Plain
        """)
        #expect(dashboard.background?.css == "center / cover no-repeat url(\"/local/wall.png\") fixed")
        #expect(dashboard.background?.image == nil)
        let background = try #require(dashboard.views[0].background)
        #expect(background.css == nil)
        #expect(background.image == HADashboardImage(path: "/local/view.png"))
        #expect(background.opacity == 40)
        #expect(background.size == .cover)
        #expect(background.alignment == .topLeft)
        #expect(background.repeat == .noRepeat)
        #expect(background.attachment == .fixed)
        #expect(dashboard.views[1].background == nil)
    }

    @Test func aViewReadsHowItIsShown() throws {
        let view = HADashboardParser.view(from: try HADashboardValue(yaml: """
        title: Home
        icon: mdi:home
        show_icon_and_title: true
        theme: midnight
        dense_section_placement: true
        top_margin: true
        footer:
          max_width: 400
          card:
            type: tile
            entity: light.ceiling
        """))
        #expect(view.showsIconAndTitle)
        #expect(view.theme == "midnight")
        #expect(view.placesSectionsDensely)
        #expect(view.hasTopMargin)
        #expect(!view.isPanel)
        #expect(view.footer?.maxWidth == 400)
        #expect(view.footer?.card?.type == "tile")
        #expect(view.allCards.isEmpty)
    }

    @Test func whoSeesAViewIsEveryoneNobodyOrSomeUsers() throws {
        #expect(HADashboardParser.view(from: [:]).visibility == .everyone)
        #expect(HADashboardParser.view(from: ["visible": true]).visibility == .everyone)
        #expect(HADashboardParser.view(from: ["visible": false]).visibility == .nobody)
        let some = HADashboardParser.view(from: ["visible": [["user": "user-1"], ["user": "user-2"]]]).visibility
        #expect(some == .users(["user-1", "user-2"]))
        #expect(some.includes(userId: "user-1"))
        #expect(!some.includes(userId: "user-3"))
        #expect(!some.includes(userId: nil))
        #expect(HADashboardViewVisibility.everyone.includes(userId: nil))
        #expect(!HADashboardViewVisibility.nobody.includes(userId: "user-1"))
    }

    @Test func aSectionReadsItsBackgroundSpanAndTheme() throws {
        let view = HADashboardParser.view(from: try HADashboardValue(yaml: """
        type: sections
        sections:
          - background: true
            row_span: 2
            column_span: 3
            theme: midnight
            cards: []
          - background:
              color: red
              opacity: 20
            cards: []
          - background: false
            cards: []
          - cards: []
        """))
        #expect(view.sections.map(\.background) == [
            HADashboardSectionBackground(),
            HADashboardSectionBackground(color: "red", opacity: 20),
            nil,
            nil,
        ])
        #expect(view.sections[0].rowSpan == 2)
        #expect(view.sections[0].columnSpan == 3)
        #expect(view.sections[0].theme == "midnight")
        #expect(view.sections[3].rowSpan == 1)
        #expect(HADashboardSectionBackground.defaultOpacity == 50)
    }

    @Test func aSectionHoldsBadgesAndSectionsOfItsOwn() throws {
        let view = HADashboardParser.view(from: try HADashboardValue(yaml: """
        type: sections
        sections:
          - badges:
              - sensor.temperature
            cards:
              - type: tile
                entity: light.outer
            sections:
              - cards:
                  - type: tile
                    entity: light.inner
                  - type: custom:fancy-card
        """))
        let section = try #require(view.sections.first)
        #expect(section.badges.map(\.type) == ["entity"])
        #expect(section.sections.count == 1)
        #expect(section.allCards.compactMap(\.entityId) == ["light.outer", "light.inner"])
        #expect(view.allCards.count == 3)
        #expect(view.unknownCardTypes == ["custom:fancy-card"])
    }

    @Test func aCardKeepsWhereAViewLayoutPutsItAndWhetherItIsLeftOut() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.ceiling
        disabled: true
        view_layout:
          position: sidebar
        """)
        #expect(card.isDisabled)
        #expect(card.viewLayout?["position"]?.stringValue == "sidebar")
    }
}
