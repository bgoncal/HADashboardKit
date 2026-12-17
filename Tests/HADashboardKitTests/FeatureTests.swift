import HADashboardKit
import Testing

/// A feature is read with the options the frontend gives its kind.
struct FeatureTests {
    private func features(_ yaml: String) throws -> [HADashboardCardFeature] {
        let card = try HADashboardParser.card(yaml: "type: tile\nentity: climate.living\nfeatures:\n\(yaml)")
        guard case let .tile(tile) = card.content else {
            return []
        }
        return tile.features
    }

    @Test func theChoicesAFeatureIsLimitedToAreReadUnderWhateverItsKindCallsThem() throws {
        let read = try features("""
          - type: climate-hvac-modes
            style: icons
            hvac_modes: [heat, cool]
          - type: fan-preset-modes
            style: dropdown
            preset_modes: [eco]
          - type: select-options
            options: [one, two]
          - type: vacuum-commands
            commands: [start_pause, return_home]
          - type: media-player-playback
            controls: [media_play_pause, volume_up]
            hide_disabled_controls: true
          - type: counter-actions
            actions: [increment]
          - type: alarm-modes
        """)
        #expect(read.map(\.kind) == [
            .climateHvacModes, .fanPresetModes, .selectOptions, .vacuumCommands, .mediaPlayerPlayback,
            .counterActions, .alarmModes,
        ])
        #expect(read.map(\.choices) == [
            ["heat", "cool"], ["eco"], ["one", "two"], ["start_pause", "return_home"],
            ["media_play_pause", "volume_up"], ["increment"], nil,
        ])
        #expect(read.map(\.style) == [.icons, .dropdown, nil, nil, nil, nil, nil])
        #expect(read[4].hidesDisabledControls == true)
    }

    @Test func controlsIsOneWordForALightAndAListForAnArea() throws {
        let read = try features("""
          - type: light-color
            controls: hue_saturation
          - type: area-controls
            controls:
              - light
              - entity_id: switch.kettle
        """)
        #expect(read[0].lightColorControl == .hueSaturation)
        #expect(read[0].areaControls == nil)
        #expect(read[1].areaControls == [.domain("light"), .entity("switch.kettle")])
        #expect(read[1].lightColorControl == nil)
    }

    @Test func theOtherOptionsAreReadAsWritten() throws {
        let read = try features("""
          - type: button
            action_name: Press
            data:
              speed: 2
          - type: media-player-volume-buttons
            step: 5
            show_mute_button: true
          - type: update-actions
            backup: ask
          - type: trend-graph
            hours_to_show: 48
            detail: true
          - type: precipitation-forecast
            forecast_type: twice_daily
            days_to_show: 3
            precipitation_type: probability
            color: blue
          - type: temperature-forecast
            show_labels: true
          - type: bar-gauge
            min: 10
            max: 90
            segments:
              - from: 10
                color: green
              - from: 50
                color: red
        """)
        #expect(read[0].actionName == "Press")
        #expect(read[0].data?["speed"]?.intValue == 2)
        #expect(read[1].step == 5)
        #expect(read[1].showsMuteButton == true)
        #expect(read[2].backup == .ask)
        #expect(read[3].hoursToShow == 48)
        #expect(read[3].showsDetail == true)
        #expect(read[4].forecastType == .twiceDaily)
        #expect(read[4].daysToShow == 3)
        #expect(read[4].precipitationType == .probability)
        #expect(read[4].color == "blue")
        #expect(read[5].showsLabels == true)
        #expect(read[6].min == 10)
        #expect(read[6].max == 90)
        #expect(read[6].segments.map(\.from) == [10, 50])
        #expect(read[6].segments.map(\.color) == ["green", "red"])
    }

    @Test func aWordThisVersionDoesNotKnowIsUnknownRatherThanLeftOut() throws {
        let read = try features("  - type: fan-speed\n    style: dial")
        #expect(read[0].style == .unknown)
    }
}
