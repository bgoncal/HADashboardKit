import Foundation

/// A radio frequency entity as `radio_frequency/list` gives it (`RadioFrequencyDevice`): a
/// transmitter or a receiver, with the frequencies and modulations it supports.
public struct RadioFrequencyDevice: Equatable, Sendable, Identifiable {
    public var entityId: String
    public var deviceId: String?
    public var configEntryId: String?
    /// The ranges it supports, each from a frequency to another, in hertz.
    public var frequencyRanges: [ClosedRange<Double>]
    public var modulations: [String]
    public var type: RadioFrequencyDeviceType

    public var id: String { entityId }

    public init(
        entityId: String,
        deviceId: String? = nil,
        configEntryId: String? = nil,
        frequencyRanges: [ClosedRange<Double>] = [],
        modulations: [String] = [],
        type: RadioFrequencyDeviceType
    ) {
        self.entityId = entityId
        self.deviceId = deviceId
        self.configEntryId = configEntryId
        self.frequencyRanges = frequencyRanges
        self.modulations = modulations
        self.type = type
    }

    /// The entities of a `radio_frequency/list` answer: the transmitters, then the receivers
    /// (`fetchRadioFrequencyDevices`).
    public static func list(from value: HADashboardValue) -> [RadioFrequencyDevice] {
        func read(_ key: String, _ type: RadioFrequencyDeviceType) -> [RadioFrequencyDevice] {
            (value[key]?.arrayValue ?? []).compactMap { entity in
                guard let entityId = entity["entity_id"]?.stringValue else {
                    return nil
                }
                return RadioFrequencyDevice(
                    entityId: entityId,
                    deviceId: entity["device_id"]?.stringValue,
                    configEntryId: entity["config_entry_id"]?.stringValue,
                    frequencyRanges: (entity["supported_frequency_ranges"]?.arrayValue ?? []).compactMap { range in
                        guard let bounds = range.arrayValue, bounds.count == 2, let low = bounds[0].doubleValue,
                              let high = bounds[1].doubleValue, low <= high else {
                            return nil
                        }
                        return low ... high
                    },
                    modulations: entity["supported_modulations"]?.stringArrayValue ?? [],
                    type: type
                )
            }
        }
        return read("transmitters", .transmitter) + read("receivers", .receiver)
    }

    /// `formatFrequency`: a frequency in the largest unit that keeps its number at one or above,
    /// with three decimals at most.
    public static func formatted(frequency hertz: Double, locale: Locale) -> String {
        let units: [(Double, String)] = [(1e9, "GHz"), (1e6, "MHz"), (1e3, "kHz"), (1, "Hz")]
        let (divisor, unit) = units.first { abs(hertz) >= $0.0 } ?? (1, "Hz")
        let number = (hertz / divisor).formatted(.number.precision(.fractionLength(0 ... 3)).locale(locale))
        return "\(number) \(unit)"
    }

    /// `formatFrequencyRanges`: the ranges separated by commas, a range that is one frequency
    /// written once.
    public func formattedFrequencies(locale: Locale) -> String {
        frequencyRanges.map { range in
            range.lowerBound == range.upperBound
                ? Self.formatted(frequency: range.lowerBound, locale: locale)
                : "\(Self.formatted(frequency: range.lowerBound, locale: locale)) – "
                    + Self.formatted(frequency: range.upperBound, locale: locale)
        }.joined(separator: ", ")
    }
}
