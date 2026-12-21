/// What a humidifier is doing right now: the values of its `action` attribute, core's
/// `HumidifierAction`.
public enum HumidifierAction: String, CaseIterable, Sendable {
    case drying
    case humidifying
    case idle
    case off
    /// Anything core adds later, which reads as doing nothing.
    case unknown

    /// The action an entity reports, `nil` when it reports none.
    public init?(value: String?) {
        guard let value else {
            return nil
        }
        self = Self(rawValue: value) ?? .unknown
    }

    /// Whether the humidifier is at work, which gives its dial the glow of its state colour: the
    /// frontend's `HUMIDIFIER_ACTION_MODE`, whose working actions map to `on`.
    public var isWorking: Bool {
        self == .drying || self == .humidifying
    }
}
