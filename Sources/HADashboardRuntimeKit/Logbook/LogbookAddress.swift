import Foundation

/// The address of the logbook page about a set of entities, from the start of yesterday on: where
/// the logbook card's "Show more" leads.
public enum LogbookAddress {
    public static func path(entities: [String], now: Date, timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var components = URLComponents()
        components.path = "/logbook"
        components.queryItems = [
            URLQueryItem(name: "start_date", value: formatter.string(from: start)),
            URLQueryItem(name: "back", value: "1"),
            URLQueryItem(name: "entity_id", value: entities.joined(separator: ",")),
        ]
        return components.string ?? "/logbook"
    }
}
