import Foundation
import HAKit

/// What a siren can be told when it is turned on: a tone, a volume, how long to sound. The
/// frontend's `ha-more-info-siren-advanced-controls`, which `more-info-siren` offers as "More
/// controls" when a siren supports any of them.
public struct SirenControls: Equatable, Sendable {
    /// One of the siren's tones: what the action is given, and what the user reads.
    public struct Tone: Equatable, Identifiable, Sendable {
        public let id: String
        public let name: String

        public init(id: String, name: String) {
            self.id = id
            self.name = name
        }
    }

    /// `SirenEntityFeature.TONES`.
    public static let tonesFeature = 4
    /// `SirenEntityFeature.VOLUME_SET`.
    public static let volumeFeature = 8
    /// `SirenEntityFeature.DURATION`.
    public static let durationFeature = 16

    /// The tones to pick from, in the order the siren gives them; empty when it has none.
    public let tones: [Tone]
    public let setsVolume: Bool
    public let setsDuration: Bool

    public init(tones: [Tone], setsVolume: Bool, setsDuration: Bool) {
        self.tones = tones
        self.setsVolume = setsVolume
        self.setsDuration = setsDuration
    }

    /// Reads a siren's features and `available_tones`, which is either a list of names (each its
    /// own id) or a dictionary of ids to names.
    public init(entity: HAEntity) {
        let attributes = DashboardEntityAttributes(entity)
        var tones: [Tone] = []
        if attributes.supports(Self.tonesFeature) {
            let available = entity.attributes.dictionary["available_tones"]
            if let list = available as? [Any] {
                tones = list.map { "\($0)" }.map { Tone(id: $0, name: $0) }
            } else if let dictionary = available as? [String: Any] {
                // The frontend lists them as `Object.entries` does: integer keys in ascending
                // order, the others in the order written, which a dictionary has lost; by id.
                tones = dictionary.keys
                    .sorted { lhs, rhs in
                        switch (Int(lhs), Int(rhs)) {
                        case let (left?, right?): left < right
                        case (.some, nil): true
                        case (nil, .some): false
                        case (nil, nil): lhs < rhs
                        }
                    }
                    .map { Tone(id: $0, name: dictionary[$0].map { "\($0)" } ?? $0) }
            }
        }
        self.init(
            tones: tones,
            setsVolume: attributes.supports(Self.volumeFeature),
            setsDuration: attributes.supports(Self.durationFeature)
        )
    }

    /// Whether there is anything to set before turning the siren on, so that "More controls" is
    /// offered.
    public var hasAdvancedControls: Bool {
        !tones.isEmpty || setsVolume || setsDuration
    }

    /// What `siren.turn_on` is called with: what was set, and nothing for what was not.
    ///
    /// - Parameters:
    ///   - volume: From 0 to 1, as the action takes it.
    ///   - duration: In seconds.
    public static func turnOnData(tone: String?, volume: Double?, duration: Int?) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        if let tone {
            data["tone"] = .string(tone)
        }
        if let volume {
            data["volume_level"] = .number(volume)
        }
        if let duration {
            data["duration"] = .number(Double(duration))
        }
        return data
    }
}
