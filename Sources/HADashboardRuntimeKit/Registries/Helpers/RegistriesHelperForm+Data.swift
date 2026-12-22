import Foundation

public extension RegistriesHelperForm {
    /// What the form of a new helper starts with: each form's defaults (`set item(undefined)`).
    static func initialData(for domain: HelperDomain) -> [String: HADashboardValue] {
        data(of: nil, domain: domain)
    }

    /// What the form shows of a helper as the server lists it (`<domain>/list`), or of a new one:
    /// each form's `set item`, with the same defaults for what the helper leaves out.
    static func data(of item: [String: HADashboardValue]?, domain: HelperDomain) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        data["name"] = text(item?["name"])
        data["icon"] = text(item?["icon"])
        switch domain {
        case .inputBoolean:
            data["initial"] = .string(RegistriesHelperInitialState(initial: item?["initial"]).rawValue)
        case .inputButton:
            break
        case .inputDatetime:
            data["mode"] = .string(RegistriesHelperDateTimeMode(
                hasDate: item?["has_date"]?.boolValue ?? false,
                hasTime: item?["has_time"]?.boolValue ?? false
            ).rawValue)
        case .inputNumber:
            data["min"] = .number(number(item?["min"]) ?? 0)
            data["max"] = .number(number(item?["max"]) ?? 100)
            data["mode"] = text(item?["mode"]) ?? .string(RegistriesHelperNumberMode.slider.rawValue)
            data["step"] = .number(number(item?["step"]) ?? 1)
            data["device_class"] = text(item?["device_class"])
            data["unit_of_measurement"] = text(item?["unit_of_measurement"])
        case .inputSelect:
            data["options"] = .array((item?["options"]?.stringArrayValue ?? []).map(HADashboardValue.string))
        case .inputText:
            // `item.max || 100`, `item.min || 0`: a length of zero reads as left out.
            data["min"] = .number(number(item?["min"]) ?? 0)
            data["max"] = .number(number(item?["max"]).flatMap { $0 == 0 ? nil : $0 } ?? 100)
            data["mode"] = text(item?["mode"]) ?? .string(RegistriesHelperTextMode.text.rawValue)
            data["pattern"] = text(item?["pattern"])
        case .counter:
            data["minimum"] = number(item?["minimum"]).map(HADashboardValue.number)
            data["maximum"] = number(item?["maximum"]).map(HADashboardValue.number)
            data["initial"] = .number(number(item?["initial"]) ?? 0)
            data["step"] = .number(number(item?["step"]) ?? 1)
            data["restore"] = .bool(item?["restore"]?.boolValue ?? true)
        case .timer:
            data["duration"] = duration(item?["duration"])
            data["restore"] = .bool(item?["restore"]?.boolValue ?? false)
        case .schedule:
            data.merge(RegistriesScheduleWeek(item ?? [:]).values) { _, day in day }
        }
        return data
    }

    /// A timer's duration as the form's duration input shows it, in hours, minutes and whole
    /// seconds: `createDurationData` of `H:MM:SS`, of seconds as a number, or of the parts as a
    /// mapping. A helper with none shows `00:00:00`.
    static func duration(_ value: HADashboardValue?) -> HADashboardValue {
        var seconds = 0.0
        switch value {
        case let .number(number):
            seconds = number
        case let .string(text):
            let parts = text.trimmingCharacters(in: .whitespaces)
                .split(separator: ":", omittingEmptySubsequences: false)
                .map { Double($0) ?? 0 }
            if parts.count == 1 {
                seconds = parts[0]
            } else if parts.count <= 3 {
                seconds = parts[0] * 3600 + parts[1] * 60 + (parts.count == 3 ? parts[2] : 0)
            }
        case let .object(parts):
            seconds = (parts["hours"]?.doubleValue ?? 0) * 3600 + (parts["minutes"]?.doubleValue ?? 0) * 60
                + (parts["seconds"]?.doubleValue ?? 0)
        default:
            break
        }
        let total = Int(abs(seconds))
        return [
            "hours": .number(Double(total / 3600)),
            "minutes": .number(Double(total / 60 % 60)),
            "seconds": .number(Double(total % 60)),
        ]
    }

    /// A text of the helper, `nil` when it has none or an empty one.
    private static func text(_ value: HADashboardValue?) -> HADashboardValue? {
        guard case let .string(text)? = value, !text.isEmpty else {
            return nil
        }
        return .string(text)
    }

    /// A number of the helper, `nil` when it has none.
    private static func number(_ value: HADashboardValue?) -> Double? {
        guard case let .number(number)? = value else {
            return nil
        }
        return number
    }
}
