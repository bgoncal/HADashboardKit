import Foundation

/// One entry of the system log (`LoggedError`): a message an integration logged at warning or
/// above, with how often and when it was logged, grouped by where it came from.
public struct SystemLogEntry: Identifiable, Equatable, Sendable {
    /// The logger's name (`homeassistant.components.hue.light`).
    public var name: String
    /// The messages logged under it, the first one being what the list shows.
    public var messages: [String]
    public var level: SystemLogLevel
    /// The file and line the message was logged from.
    public var source: (file: String, line: Int)
    public var exception: String
    public var count: Int
    /// When it was last logged.
    public var timestamp: Date
    public var firstOccurred: Date

    public var id: String {
        "\(name)|\(source.file)|\(source.line)|\(messages.first ?? "")"
    }

    public init(
        name: String,
        messages: [String],
        level: SystemLogLevel,
        source: (file: String, line: Int),
        exception: String = "",
        count: Int = 1,
        timestamp: Date,
        firstOccurred: Date? = nil
    ) {
        self.name = name
        self.messages = messages
        self.level = level
        self.source = source
        self.exception = exception
        self.count = count
        self.timestamp = timestamp
        self.firstOccurred = firstOccurred ?? timestamp
    }

    /// An entry of the `system_log/list` answer; `nil` for one with no logger.
    public init?(value: HADashboardValue) {
        guard let name = value["name"]?.stringValue else {
            return nil
        }
        let source = value["source"]?.arrayValue ?? []
        let timestamp = Date(timeIntervalSince1970: value["timestamp"]?.doubleValue ?? 0)
        self.init(
            name: name,
            messages: value["message"]?.stringArrayValue ?? [],
            level: SystemLogLevel(name: value["level"]?.stringValue),
            source: (source.first?.stringValue ?? "", source.dropFirst().first?.intValue ?? 0),
            exception: value["exception"]?.stringValue ?? "",
            count: value["count"]?.intValue ?? 1,
            timestamp: timestamp,
            firstOccurred: value["first_occurred"]?.doubleValue.map(Date.init(timeIntervalSince1970:))
        )
    }

    /// Every entry of a `system_log/list` answer, as the server orders them.
    public static func entries(in value: HADashboardValue) -> [SystemLogEntry] {
        (value.arrayValue ?? []).compactMap(SystemLogEntry.init(value:))
    }

    /// The integration that logged it, from the logger's name or the file
    /// (`getLoggedErrorIntegration`).
    public var integration: String? {
        let nameParts = name.split(separator: ".").map(String.init)
        if name.hasPrefix("homeassistant.components."), nameParts.count > 2 {
            return nameParts[2]
        }
        if name.hasPrefix("custom_components."), nameParts.count > 1 {
            return nameParts[1]
        }
        let fileParts = source.file.split(separator: "/").map(String.init)
        if source.file.hasPrefix("custom_components/"), fileParts.count > 1 {
            return fileParts[1]
        }
        if source.file.hasPrefix("homeassistant/components/"), fileParts.count > 2 {
            return fileParts[2]
        }
        if source.file.hasPrefix("components/"), fileParts.count > 1 {
            return fileParts[1]
        }
        return nil
    }

    /// Whether a custom integration logged it (`isCustomIntegrationError`).
    public var isFromCustomIntegration: Bool {
        name.hasPrefix("custom_components.") || source.file.hasPrefix("custom_components/")
    }

    /// Whether a search finds it: in its messages, its logger, its file or its exception.
    public func matches(search: String) -> Bool {
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return true
        }
        return messages.contains { $0.localizedCaseInsensitiveContains(query) }
            || name.localizedCaseInsensitiveContains(query)
            || source.file.localizedCaseInsensitiveContains(query)
            || exception.localizedCaseInsensitiveContains(query)
    }

    public static func == (lhs: SystemLogEntry, rhs: SystemLogEntry) -> Bool {
        lhs.name == rhs.name && lhs.messages == rhs.messages && lhs.level == rhs.level
            && lhs.source.file == rhs.source.file && lhs.source.line == rhs.source.line
            && lhs.exception == rhs.exception && lhs.count == rhs.count && lhs.timestamp == rhs.timestamp
            && lhs.firstOccurred == rhs.firstOccurred
    }
}
