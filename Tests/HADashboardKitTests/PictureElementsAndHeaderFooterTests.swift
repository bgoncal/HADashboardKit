import HADashboardKit
import Testing

/// What sits over a picture and what sits over or under the rows of an entities card.
struct PictureElementsAndHeaderFooterTests {
    private static let pictureElements = """
    type: picture-elements
    image:
      media_content_id: media-source://image/image.floorplan
      media_content_type: image/png
    dark_mode_image: /local/floorplan-dark.png
    dark_mode_filter: brightness(0.8)
    elements:
      - type: state-icon
        entity: light.ceiling
        state_color: true
        tap_action:
          action: toggle
        style:
          top: 30%
          left: 40%
      - type: state-label
        entity: sensor.temperature
        attribute: temperature
        prefix: "T "
        suffix: " °C"
      - type: service-button
        title: All off
        action: light.turn_off
        target:
          area_id: kitchen
      - type: image
        camera_image: camera.door
        camera_view: live
        aspect_ratio: "16:9"
      - type: conditional
        conditions:
          - condition: state
            entity: light.ceiling
            state: "on"
        elements:
          - type: icon
            icon: mdi:lightbulb
          - type: custom:fancy-element
    """

    private func elements() throws -> (HADashboardCard, HADashboardPictureElementsCard) {
        let card = try HADashboardParser.card(yaml: Self.pictureElements)
        guard case let .pictureElements(picture) = card.content else {
            throw HADashboardParserError.notADashboard
        }
        return (card, picture)
    }

    @Test func thePictureIsAPathOrSomethingFromTheMediaLibrary() throws {
        let (_, picture) = try elements()
        #expect(picture.image?.path == nil)
        #expect(picture.image?.mediaContentId == "media-source://image/image.floorplan")
        #expect(picture.image?.mediaContentType == "image/png")
        #expect(picture.darkModeImage == HADashboardImage(path: "/local/floorplan-dark.png"))
        #expect(picture.darkModeFilter == "brightness(0.8)")
    }

    @Test func everyElementIsReadWithWhatItsKindHas() throws {
        let (_, picture) = try elements()
        #expect(picture.elements.map(\.kind) == [.stateIcon, .stateLabel, .serviceButton, .image, .conditional])
        let icon = picture.elements[0]
        #expect(icon.entity == "light.ceiling")
        #expect(icon.usesStateColor == true)
        #expect(icon.tapAction == .toggle)
        #expect(icon.style == ["top": "30%", "left": "40%"])
        let label = picture.elements[1]
        #expect(label.attribute == "temperature")
        #expect(label.prefix == "T ")
        #expect(label.suffix == " °C")
        let button = picture.elements[2]
        #expect(button.title == "All off")
        #expect(button.call == HADashboardServiceCall(
            domain: "light",
            service: "turn_off",
            target: ["area_id": "kitchen"]
        ))
        let image = picture.elements[3]
        #expect(image.cameraImage == "camera.door")
        #expect(image.cameraView == .live)
        #expect(image.aspectRatio == "16:9")
    }

    @Test func aConditionalElementHoldsElementsAndItsUnknownOnesAreFound() throws {
        let (card, picture) = try elements()
        let conditional = picture.elements[4]
        #expect(conditional.conditions.count == 1)
        #expect(conditional.elements.map(\.kind) == [.icon, .unknown("custom:fancy-element")])
        #expect(conditional.elements[0].icon == "mdi:lightbulb")
        #expect(card.unknownTypes == ["picture-elements:custom:fancy-element"])
    }

    @Test func anEntitiesCardReadsItsHeaderAndFooter() throws {
        let card = try HADashboardParser.card(yaml: """
        type: entities
        entities: [light.ceiling]
        header:
          type: picture
          image: /local/header.png
          alt_text: The living room
          tap_action:
            action: navigate
            navigation_path: /lovelace/living
        footer:
          type: graph
          entity: sensor.temperature
          hours_to_show: 12
          detail: 2
          limits:
            min: 10
            max: 30
        """)
        guard case let .entities(entities) = card.content, case let .picture(header) = entities.header,
              case let .graph(footer) = entities.footer else {
            Issue.record("the header or the footer was not read")
            return
        }
        #expect(header.image == "/local/header.png")
        #expect(header.altText == "The living room")
        #expect(header.tapAction == .navigate(path: "/lovelace/living", replace: false))
        #expect(footer.entity == "sensor.temperature")
        #expect(footer.hoursToShow == 12)
        #expect(footer.detail == 2)
        #expect(footer.limits?.min == 10)
        #expect(footer.limits?.max == 30)
    }

    @Test func aButtonsFooterIsEntitiesAndACustomOneKeepsItsType() throws {
        let card = try HADashboardParser.card(yaml: """
        type: entities
        entities: [light.ceiling]
        header:
          type: custom:fancy-header
        footer:
          type: buttons
          entities:
            - light.a
            - entity: light.b
              name: B
        """)
        guard case let .entities(entities) = card.content, case let .buttons(buttons) = entities.footer else {
            Issue.record("the footer was not read")
            return
        }
        #expect(entities.header == .unknown("custom:fancy-header"))
        #expect(buttons.map(\.entity) == ["light.a", "light.b"])
        #expect(buttons[1].name == .text("B"))
    }
}
