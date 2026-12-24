import Foundation
import HADashboardTVKit

/// Stands in for the lists, timers and calendars a server would have.
enum DemoLists {
    static func todoItems() -> [HADashboardValue] {
        [
            ["uid": "1", "summary": "Milk", "status": "needs_action"],
            ["uid": "2", "summary": "Coffee beans", "status": "needs_action"],
            ["uid": "3", "summary": "Wrapping paper", "status": "needs_action", "due": .string(day(0))],
            ["uid": "4", "summary": "Batteries, AA", "status": "needs_action", "due": .string(day(-2))],
            ["uid": "5", "summary": "Bread", "status": "completed"],
        ]
    }

    static func timers() -> [HADashboardValue] {
        let formatter = ISO8601DateFormatter()
        return [
            [
                "timer_id": "a", "name": "Pasta", "status": "active", "created_duration": 600, "total_duration": 600,
                "finishes_at": .string(formatter.string(from: Date().addingTimeInterval(372))),
            ],
            [
                "timer_id": "b",
                "status": "paused",
                "created_duration": 240,
                "total_duration": 240,
                "paused_remaining": 192,
            ],
            [
                "timer_id": "c", "name": "Tea", "status": "finished", "created_duration": 180, "total_duration": 180,
                "ended_at": .string(formatter.string(from: Date())),
            ],
        ]
    }

    static func events(of entityId: String) -> [HADashboardValue] {
        entityId == "calendar.holidays"
            ? [
                ["uid": "h", "summary": "A day off", "start": .string(day(0)), "end": .string(day(1))],
                ["uid": "h2", "summary": "A long weekend", "start": .string(day(5)), "end": .string(day(8))],
            ]
            : [
                [
                    "uid": "f", "summary": "Dinner at home", "start": .string("\(day(0))T19:00:00Z"),
                    "end": .string("\(day(0))T22:00:00Z"), "location": "Dining room",
                    "description": "Bring a dessert.",
                ],
                [
                    "uid": "g",
                    "summary": "Dentist",
                    "start": .string("\(day(2))T09:30:00Z"),
                    "end": .string("\(day(2))T10:00:00Z"),
                ],
            ]
    }

    private static func day(_ offset: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Calendar.current.date(byAdding: .day, value: offset, to: Date()) ?? Date())
    }
}
