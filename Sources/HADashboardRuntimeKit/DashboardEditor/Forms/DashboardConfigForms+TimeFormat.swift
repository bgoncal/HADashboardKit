import HADashboardKit
import HAEntityDisplayKit
import HAKit

/// Whether what a card says about an entity has a time in it, whose format can then be picked: the
/// frontend's `entityContentHasTimestamp` and `entityContentHasDate`.
extension DashboardConfigForms {
    /// The field for the format, when something is shown in it.
    static func timeFormat(entityId: String?, entity: HAEntity?, lines: [[HADashboardEntityContentPart]])
        -> HADashboardValue? {
        let hasTimestamp = lines.contains { showsTimestamp($0, entityId: entityId, entity: entity) }
        let hasDate = lines.contains { showsState($0) } && hasDateState(entity)
        return timeFormat(hasTimestamp: hasTimestamp, hasDate: hasDate)
    }

    static func timeFormat(hasTimestamp: Bool, hasDate: Bool) -> HADashboardValue? {
        guard hasTimestamp || hasDate else {
            return nil
        }
        return field("time_format", ["ui_time_format": ["date_only": .bool(hasDate && !hasTimestamp)]])
    }

    /// The pieces a line is made of: those it has when its configuration says nothing.
    static func parts(_ value: HADashboardValue?, default parts: [HADashboardEntityContentPart] = [])
        -> [HADashboardEntityContentPart] {
        guard let value, !value.isNull else {
            return parts
        }
        return DashboardContentNotation.content.items(value).map(DashboardContentNotation.content.part)
    }

    static func showsTimestamp(
        _ parts: [HADashboardEntityContentPart],
        entityId: String?,
        entity: HAEntity?
    ) -> Bool {
        let domain = DashboardConfigFormSource.domain(of: entityId)
        let attributes = domain.flatMap { timestampAttributes[$0] } ?? []
        return parts.contains { part in
            switch part {
            case let .state(variant?): variant == "last_changed" || variant == "last_updated"
            case .state(nil): domain?.stateIsTimestamp == true || isTimestampSensor(entity)
            case let .attribute(attribute): attribute == "last_triggered" || attributes.contains(attribute)
            default: false
            }
        }
    }

    static func isTimestampSensor(_ entity: HAEntity?) -> Bool {
        entity?.domain == Domain.sensor.rawValue && SensorTimestampDeviceClass
            .contains(deviceClass: DashboardEntityAttributes(entity).string("device_class"))
    }

    /// Whether the state of the entity is a day without a time.
    static func hasDateState(_ entity: HAEntity?) -> Bool {
        let attributes = DashboardEntityAttributes(entity)
        switch entity.flatMap({ Domain(rawValue: $0.domain) }) {
        case .sensor: return attributes.string("device_class") == "date"
        case .inputDatetime: return attributes.bool("has_date") == true && attributes.bool("has_time") == false
        case .date: return true
        default: return false
        }
    }

    private static func showsState(_ parts: [HADashboardEntityContentPart]) -> Bool {
        parts.contains(.state(variant: nil))
    }

    private static let timestampAttributes: [Domain: Set<String>] = [
        .calendar: ["start_time", "end_time"],
        .inputDatetime: ["timestamp"],
        .sun: ["next_dawn", "next_dusk", "next_midnight", "next_noon", "next_rising", "next_setting"],
        .timer: ["finishes_at"],
    ]
}
