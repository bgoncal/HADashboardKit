import Foundation

/// When an automation, a script or a scene last ran, as the frontend's lists say it
/// (`renderRelativeTimeColumn`): how long ago for the last few days, the date and the time for
/// anything older, with the year when it is not this one.
public enum AutomationsLastRun {
    /// How many whole days back the moment is still said as how long ago.
    static let relativeDays = 3

    /// - Parameter never: what to say of one that never ran.
    public static func text(
        _ date: Date?,
        now: Date = Date(),
        presenter: DashboardEntityPresenter,
        never: String
    ) -> String {
        guard let date else {
            return never
        }
        let days = Int(now.timeIntervalSince(date) / 86400)
        guard days > relativeDays else {
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = presenter.language
            formatter.dateTimeStyle = .named
            return formatter.localizedString(for: date, relativeTo: now)
        }
        return presenter.shortDateTimeText(date, now: now)
    }
}
