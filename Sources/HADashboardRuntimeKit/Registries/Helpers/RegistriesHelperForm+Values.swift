import Foundation

public extension RegistriesHelperForm {
    /// The helper as the form sends it: what the server listed of it (without its id), or what a
    /// new one starts as, with what was changed in the form written over it the way each form's
    /// handlers write it. What was left as shown is not written, as in the frontend, which only
    /// fires for a change: a new counter with a name sends its name alone.
    static func values(
        _ data: [String: HADashboardValue],
        domain: HelperDomain,
        item: [String: HADashboardValue]? = nil
    ) -> [String: HADashboardValue] {
        var result = item ?? newItem(for: domain)
        result["id"] = nil
        let shown = self.data(of: item, domain: domain)
        for (key, rule) in rules(for: domain) where filled(data[key]) != filled(shown[key]) {
            rule.write(data[key], as: key, into: &result)
        }
        switch domain {
        case .inputDatetime:
            // `this._item.has_date = !item.has_date && !item.has_time ? true : item.has_date`.
            if result["has_date"]?.boolValue != true, result["has_time"]?.boolValue != true {
                result["has_date"] = .bool(true)
            }
        case .schedule:
            // `{ ...this.item, ...week }`: the seven days, once one of them changed.
            let week = RegistriesScheduleWeek(data)
            if week != RegistriesScheduleWeek(item ?? [:]) {
                result.merge(week.values) { _, day in day }
            }
        default:
            break
        }
        return result
    }

    /// Creates the helper, or updates the one the server listed with an id: `<domain>/create` with
    /// the helper, or `<domain>/update` with its id and the helper.
    static func request(
        _ data: [String: HADashboardValue],
        domain: HelperDomain,
        item: [String: HADashboardValue]? = nil
    ) -> RegistriesServerRequest {
        let values = values(data, domain: domain, item: item)
        if let id = item?["id"]?.stringValue {
            return .updateHelper(domain, id: id, changes: values)
        }
        return .createHelper(domain, values: values)
    }

    /// Whether the form may be sent: a helper needs a name, and a new schedule a time block, as
    /// one without any is never on.
    static func canSave(_ data: [String: HADashboardValue], domain: HelperDomain, isNew: Bool) -> Bool {
        guard !RegistriesFormValues.text(data["name"]).isEmpty else {
            return false
        }
        return !(isNew && domain == .schedule) || RegistriesScheduleWeek(data).hasBlocks
    }

    /// Whether an entity of the registry is the one of a helper just created: `_findEntityId`'s
    /// `entry.platform === domain && entry.unique_id === uniqueId`.
    static func isEntity(_ entry: HADashboardValue?, ofHelper id: String, domain: HelperDomain) -> Bool {
        entry?["platform"]?.stringValue == domain.rawValue && entry?["unique_id"]?.stringValue == id
    }

    /// What a new helper is before anything is typed: a number starts between 0 and 100.
    internal static func newItem(for domain: HelperDomain) -> [String: HADashboardValue] {
        domain == .inputNumber ? ["min": 0, "max": 100] : [:]
    }

    /// How each field of a domain's form writes its value, by the field's name.
    internal static func rules(for domain: HelperDomain) -> [(key: String, rule: RegistriesHelperFieldRule)] {
        let own: [(key: String, rule: RegistriesHelperFieldRule)] = switch domain {
        case .inputBoolean:
            [("initial", .initialState)]
        case .inputButton, .schedule:
            []
        case .inputDatetime:
            [("mode", .dateTimeMode)]
        case .inputNumber:
            [
                ("min", .numberOrZero),
                ("max", .numberOrZero),
                ("mode", .choice),
                ("step", .numberOrZero),
                ("device_class", .text),
                ("unit_of_measurement", .text),
            ]
        case .inputSelect:
            [("options", .list)]
        case .inputText:
            [("min", .numberOrRemoved), ("max", .numberOrRemoved), ("mode", .choice), ("pattern", .text)]
        case .counter:
            [
                ("minimum", .numberOrRemoved),
                ("maximum", .numberOrRemoved),
                ("initial", .numberOrRemoved),
                ("step", .numberOrRemoved),
                ("restore", .flag),
            ]
        case .timer:
            [("duration", .duration), ("restore", .flag)]
        }
        return [("name", .text), ("icon", .text)] + own
    }

    /// A field's value, an empty text read as none.
    private static func filled(_ value: HADashboardValue?) -> HADashboardValue? {
        switch value {
        case nil, .null?, .string("")?: nil
        default: value
        }
    }
}
