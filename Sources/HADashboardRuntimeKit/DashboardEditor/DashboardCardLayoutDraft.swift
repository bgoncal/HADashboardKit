import HADashboardKit

/// The size of a card in its section's grid while it is chosen (`hui-card-layout-editor`): what the
/// configuration asks for over what the card's type does, and what each control writes.
public struct DashboardCardLayoutDraft: Equatable, Sendable {
    /// The columns sizes are chosen in, unless each one can be.
    public static let columnStep = 3
    /// The rows that can be chosen.
    public static let maxRows = 12
    private static let columnsPerSectionColumn = 12

    public private(set) var config: [String: HADashboardValue]
    private let defaults: HADashboardGridOptions
    private let sectionSpan: Int

    /// - Parameters:
    ///   - defaults: What the card's type asks for.
    ///   - sectionSpan: How many columns of the view the section takes.
    public init(config: [String: HADashboardValue], defaults: HADashboardGridOptions, sectionSpan: Int = 1) {
        self.config = config
        self.defaults = defaults
        self.sectionSpan = max(1, sectionSpan)
    }

    // MARK: What there is

    /// The columns of the section the card is in.
    public var totalColumns: Int {
        Self.columnsPerSectionColumn * sectionSpan
    }

    /// The type has no opinion on its size, so it may look odd at some.
    public var isUnsupported: Bool {
        defaults == HADashboardGridOptions()
    }

    /// The configuration asks for a size of its own.
    public var isCustom: Bool {
        let own = options
        return own["columns"].map { !$0.isNull } == true || own["rows"].map { !$0.isNull } == true
    }

    public var columns: HADashboardGridColumns {
        Self.columns(options["columns"]) ?? defaults.columns ?? .count(Self.columnsPerSectionColumn)
    }

    public var rows: HADashboardGridRows {
        Self.rows(options["rows"]) ?? defaults.rows ?? .auto
    }

    public var recommendedColumns: HADashboardGridColumns {
        guard case let .count(count) = defaults.columns ?? .count(Self.columnsPerSectionColumn) else {
            return .full
        }
        return .count(clamped(count, to: columnLimits))
    }

    public var recommendedRows: HADashboardGridRows {
        guard case let .count(count) = defaults.rows ?? .auto else {
            return .auto
        }
        return .count(clamped(count, to: rowLimits))
    }

    /// The columns that can be chosen.
    public var columnLimits: ClosedRange<Int> {
        let lower = options["min_columns"]?.intValue ?? defaults.minColumns ?? 1
        let upper = min(options["max_columns"]?.intValue ?? defaults.maxColumns ?? totalColumns, totalColumns)
        return min(max(1, lower), upper)...max(1, upper)
    }

    public var rowLimits: ClosedRange<Int> {
        let lower = options["min_rows"]?.intValue ?? defaults.minRows ?? 1
        let upper = options["max_rows"]?.intValue ?? defaults.maxRows ?? Self.maxRows
        return min(max(1, lower), max(1, upper))...max(1, upper)
    }

    /// The width as a number: the whole section's when it is as wide as that.
    public var columnCount: Int {
        guard case let .count(count) = columns else {
            return totalColumns
        }
        return clamped(count, to: columnLimits)
    }

    /// Whether the width is one that only choosing each column can reach.
    public var needsPreciseColumns: Bool {
        guard case let .count(count) = columns else {
            return false
        }
        return count % Self.columnStep != 0
    }

    // MARK: What is chosen

    /// Leaves the size to the card's type.
    public mutating func useRecommended() {
        write(["columns": nil, "rows": nil])
    }

    public mutating func setColumns(_ count: Int) {
        write(["columns": .number(Double(count))])
    }

    public mutating func setRows(_ count: Int) {
        write(["rows": .number(Double(count))])
    }

    public mutating func setFullWidth(_ isFull: Bool) {
        guard !isFull else {
            return write(["columns": "full"])
        }
        switch defaults.columns ?? .count(Self.columnsPerSectionColumn) {
        case let .count(count): setColumns(count)
        case .full: setColumns(defaults.maxColumns ?? totalColumns)
        }
    }

    /// - Parameter contentRows: How many rows the card takes as it is, for a type that is as tall as
    ///   what it shows.
    public mutating func setFitsContent(_ fits: Bool, contentRows: Int = 1) {
        guard !fits else {
            return write(["rows": "auto"])
        }
        switch defaults.rows ?? .auto {
        case let .count(count): setRows(count)
        case .auto: setRows(clamped(contentRows, to: rowLimits))
        }
    }

    /// Goes back to steps of columns, which makes the card as wide as the next one.
    public mutating func roundColumns() {
        guard case let .count(count) = columns, needsPreciseColumns else {
            return
        }
        setColumns((count + Self.columnStep - 1) / Self.columnStep * Self.columnStep)
    }

    // MARK: Reading and writing

    /// `grid_options`, or the older `layout_options` in its words.
    private var options: [String: HADashboardValue] {
        if let options = config["grid_options"]?.objectValue {
            return options
        }
        guard let old = config["layout_options"]?.objectValue else {
            return [:]
        }
        var options: [String: HADashboardValue] = [:]
        for (key, value) in old {
            let name = key.hasPrefix("grid_") ? String(key.dropFirst("grid_".count)) : key
            // The older grid had four columns.
            options[name] = if name.hasSuffix("columns"), let count = value.intValue {
                .number(Double(count * Self.columnStep))
            } else {
                value
            }
        }
        return options
    }

    private mutating func write(_ changes: [String: HADashboardValue?]) {
        var options = options
        for (key, value) in changes {
            options[key] = value
        }
        config["layout_options"] = nil
        config["grid_options"] = options.isEmpty ? nil : .object(options)
    }

    private static func columns(_ value: HADashboardValue?) -> HADashboardGridColumns? {
        value?.stringValue == "full" ? .full : value?.intValue.map { .count($0) }
    }

    private static func rows(_ value: HADashboardValue?) -> HADashboardGridRows? {
        value?.stringValue == "auto" ? .auto : value?.intValue.map { .count($0) }
    }

    private func clamped(_ value: Int, to limits: ClosedRange<Int>) -> Int {
        min(max(value, limits.lowerBound), limits.upperBound)
    }
}
