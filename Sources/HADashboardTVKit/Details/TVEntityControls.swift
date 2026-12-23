#if os(tvOS)
import Foundation
import HAKit

/// What an entity's details offer the remote, by the kind of entity and the state it is in.
///
/// Everything is a button or a value moved in steps: a slider is no use to a remote that moves focus.
/// What each kind of entity can do is the runtime's to say where it has rules for it.
struct TVEntityControls {
    let presenter: DashboardEntityPresenter
    let dashboardStrings: DashboardStrings
    let strings: TVDashboardStrings

    private static let percentageStep = 10.0
    private static let defaultTemperatureStep = 0.5
    private static let playbackID = "playback"

    func controls(for entity: HAEntity) -> [TVEntityControl] {
        guard let domain = Domain(rawValue: entity.domain),
              entity.state != Domain.State.unavailable.rawValue else {
            return []
        }
        let attributes = DashboardEntityAttributes(entity)
        switch domain {
        case .light:
            return [power(entity, domain)] + brightness(attributes)
        case .fan:
            return [power(entity, domain)] + fanSpeed(attributes)
        case .switch, .inputBoolean, .siren, .humidifier, .remote, .automation:
            return [power(entity, domain)]
        case .cover:
            return cover(entity, attributes)
        case .valve:
            return [
                button("open", strings.open, .valveOpenIcon, .init(domain: .valve, service: .openValve)),
                button("close", strings.close, .valveClosedIcon, .init(domain: .valve, service: .closeValve)),
            ]
        case .lock:
            return [
                button("lock", strings.lock, .lockIcon, .init(domain: .lock, service: .lock)),
                button("unlock", strings.unlock, .lockOpenIcon, .init(domain: .lock, service: .unlock)),
            ]
        case .climate:
            return climate(entity, attributes)
        case .mediaPlayer:
            return mediaPlayer(entity)
        case .vacuum:
            return commands(FeatureCommands.vacuum(entity, commands: nil, strings: dashboardStrings), domain)
        case .lawnMower:
            return commands(FeatureCommands.lawnMower(entity, commands: nil, strings: dashboardStrings), domain)
        case .counter:
            return commands(FeatureCommands.counter(entity, actions: nil, strings: dashboardStrings), domain)
        case .button, .inputButton:
            return [button(
                "press",
                dashboardStrings.press,
                .gestureTapButtonIcon,
                .init(domain: domain, service: .press)
            )]
        case .scene, .script:
            return [button("run", dashboardStrings.run, .playIcon, .init(domain: domain, service: .turnOn))]
        case .number, .inputNumber:
            return number(entity, attributes, domain)
        case .select, .inputSelect:
            return (entity.attributes.dictionary["options"] as? [String] ?? []).map { option in
                button(
                    option,
                    presenter.stateName(option, of: entity),
                    .formatListBulletedIcon,
                    .init(domain: domain, service: .selectOption, data: ["option": .string(option)]),
                    isOn: option == entity.state
                )
            }
        default:
            return []
        }
    }

    // MARK: - By kind of entity

    private func power(_ entity: HAEntity, _ domain: Domain) -> TVEntityControl {
        let isOn = presenter.isActive(entity)
        return button(
            "power",
            isOn ? strings.turnOff : strings.turnOn,
            .powerIcon,
            .init(domain: domain, service: isOn ? .turnOff : .turnOn),
            isOn: isOn
        )
    }

    private func brightness(_ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        // A light that is off, or that is only on or off, has no brightness to say.
        guard let brightness = attributes.number("brightness") else {
            return []
        }
        // Rounded as the frontend does, and never to zero, which would turn the light off.
        let percentage = max((brightness / 255 * 100).rounded(), 1)
        return [percentageStepper("brightness", strings.brightness, percentage, minimum: 1) {
            .init(domain: .light, service: .turnOn, data: ["brightness_pct": .number($0)])
        }]
    }

    private func fanSpeed(_ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        guard let percentage = attributes.number("percentage") else {
            return []
        }
        let step = max(attributes.number("percentage_step") ?? Self.percentageStep, 1)
        return [percentageStepper("speed", strings.speed, percentage, step: step) {
            .init(domain: .fan, service: .setPercentage, data: ["percentage": .number($0.rounded())])
        }]
    }

    private func cover(_ entity: HAEntity, _ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        var controls = [
            button("open", strings.open, .arrowUpIcon, .init(domain: .cover, service: .openCover)),
            button("stop", strings.stop, .stopIcon, .init(domain: .cover, service: .stopCover)),
            button("close", strings.close, .arrowDownIcon, .init(domain: .cover, service: .closeCover)),
        ]
        if let position = attributes.number("current_position") {
            controls.append(percentageStepper("position", strings.position, position) {
                .init(domain: .cover, service: .setCoverPosition, data: ["position": .number($0)])
            })
        }
        return controls
    }

    private func climate(_ entity: HAEntity, _ attributes: DashboardEntityAttributes) -> [TVEntityControl] {
        var controls: [TVEntityControl] = []
        if let target = attributes.number("temperature") {
            let step = attributes.number("target_temp_step") ?? Self.defaultTemperatureStep
            controls.append(stepper(
                "temperature",
                strings.temperature,
                presenter.attributeText("temperature", of: entity),
                value: target,
                step: step,
                range: (attributes.number("min_temp") ?? -.infinity) ... (attributes.number("max_temp") ?? .infinity)
            ) {
                .init(domain: .climate, service: .setTemperature, data: ["temperature": .number($0)])
            })
        }
        let modes = entity.attributes.dictionary["hvac_modes"] as? [String] ?? []
        return controls + modes.map { mode in
            button(
                "mode-\(mode)",
                presenter.stateName(mode, of: entity),
                ClimateHvacMode.icon(forMode: mode),
                .init(domain: .climate, service: .setHvacMode, data: ["hvac_mode": .string(mode)]),
                isOn: mode == entity.state
            )
        }
    }

    private func mediaPlayer(_ entity: HAEntity) -> [TVEntityControl] {
        let attributes = entity.attributes.dictionary
        let buttons = MediaPlayerPresentation.buttons(
            entityId: entity.entityId,
            state: entity.state,
            attributes: attributes
        )
        // What is pressed most comes first, which is where focus starts, and power last, where a stray
        // press does not reach it.
        let isPlayback = { (media: MediaPlayerButton) in media.control == .play || media.control == .pause }
        let isPower = { (media: MediaPlayerButton) in media.control == .turnOn || media.control == .turnOff }
        func control(_ media: MediaPlayerButton) -> TVEntityControl {
            button(
                // One button under two names, so that focus stays on it as it turns into the other.
                isPlayback(media) ? Self.playbackID : media.control.rawValue,
                strings.mediaControl(media.control),
                media.icon,
                .init(
                    domain: .mediaPlayer,
                    service: media.control.service,
                    data: MediaPlayerPresentation.data(for: media.control, attributes: attributes)
                )
            )
        }
        // A player that cannot tell what it is doing offers both, which are then two buttons.
        let playback = buttons.filter(isPlayback)
        var controls = playback.count > 1
            ? playback
            .map { TVEntityControl(id: $0.control.rawValue, label: control($0).label, kind: control($0).kind) }
            : playback.map(control)
        controls += buttons.filter { !isPlayback($0) && !isPower($0) }.map(control)
        if MediaPlayerVolume.supports(entity), let volume = MediaPlayerVolume.percentage(of: entity) {
            controls.append(percentageStepper(
                "volume",
                strings.volume,
                volume,
                step: MediaPlayerVolume.defaultStep
            ) {
                .init(domain: .mediaPlayer, service: .volumeSet, data: MediaPlayerVolume.data(percentage: $0))
            })
            if MediaPlayerVolume.showsMuteButton(entity, option: nil) {
                let isMuted = MediaPlayerVolume.isMuted(entity)
                controls.append(button(
                    "mute",
                    isMuted ? strings.unmute : strings.mute,
                    MediaPlayerVolume.muteIcon(isMuted: isMuted),
                    .init(domain: .mediaPlayer, service: .volumeMute, data: MediaPlayerVolume.muteData(entity)),
                    isOn: isMuted
                ))
            }
        }
        return controls + buttons.filter(isPower).map(control)
    }

    private func number(
        _ entity: HAEntity,
        _ attributes: DashboardEntityAttributes,
        _ domain: Domain
    ) -> [TVEntityControl] {
        guard let value = Double(entity.state) else {
            return []
        }
        return [stepper(
            "value",
            strings.value,
            presenter.stateText(entity),
            value: value,
            step: attributes.number("step") ?? 1,
            range: (attributes.number("min") ?? -.infinity) ... (attributes.number("max") ?? .infinity)
        ) {
            .init(domain: domain, service: .setValue, data: ["value": .number($0)])
        }]
    }

    // MARK: - Pieces

    private func commands(_ buttons: [FeatureCommandButton], _ domain: Domain) -> [TVEntityControl] {
        buttons.filter { !$0.isDisabled }.map { command in
            button(command.id, command.label, command.icon, .init(domain: domain, service: command.service))
        }
    }

    private func button(
        _ id: String,
        _ label: String,
        _ icon: MaterialDesignIcons,
        _ call: TVEntityControl.Call,
        isOn: Bool = false
    ) -> TVEntityControl {
        TVEntityControl(id: id, label: label, kind: .button(icon: icon, call: call, isOn: isOn))
    }

    private func percentageStepper(
        _ id: String,
        _ label: String,
        _ value: Double,
        step: Double = Self.percentageStep,
        minimum: Double = 0,
        call: (Double) -> TVEntityControl.Call
    ) -> TVEntityControl {
        stepper(id, label, "\(Int(value.rounded()))%", value: value, step: step, range: minimum ... 100, call: call)
    }

    private func stepper(
        _ id: String,
        _ label: String,
        _ text: String,
        value: Double,
        step: Double,
        range: ClosedRange<Double>,
        call: (Double) -> TVEntityControl.Call
    ) -> TVEntityControl {
        TVEntityControl(id: id, label: label, kind: .stepper(
            value: text,
            decrease: value > range.lowerBound ? call(max(value - step, range.lowerBound)) : nil,
            increase: value < range.upperBound ? call(min(value + step, range.upperBound)) : nil
        ))
    }
}
#endif
