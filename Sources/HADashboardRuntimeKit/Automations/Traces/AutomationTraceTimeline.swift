import Foundation

/// A run's timeline, line by line: the frontend's `hat-trace-timeline`, ported with its renderers
/// (`ActionRenderer`, `LogbookRenderer`, `RenderedTimeTracker`) as they are written, so that a run
/// reads here as it does there. What triggered, each step with what the editors call it, what the
/// logbook says happened in between, how long passed when it is more than a second, and how the
/// run ended.
///
/// Nothing here draws: what describes a step and writes a moment is handed in.
public struct AutomationTraceTimeline {
    public var strings: AutomationsTraceStrings
    /// What the editors call a trigger, a condition or an action (`describeTrigger`,
    /// `describeCondition`, `describeAction`).
    public var describe: (HADashboardValue, AutomationElementKind) -> String
    /// A moment with its date and seconds (`formatDateTimeWithSeconds`).
    public var formatTime: (Date) -> String
    /// How long passed between two moments, without "ago" or "in" (`relativeTime` with no tense).
    public var formatElapsed: (_ from: Date, _ to: Date) -> String

    public init(
        strings: AutomationsTraceStrings = AutomationsTraceStrings(),
        describe: @escaping (HADashboardValue, AutomationElementKind) -> String,
        formatTime: @escaping (Date) -> String,
        formatElapsed: @escaping (_ from: Date, _ to: Date) -> String
    ) {
        self.strings = strings
        self.describe = describe
        self.formatTime = formatTime
        self.formatElapsed = formatElapsed
    }

    /// The lines of a run's timeline.
    ///
    /// - Parameter logbook: what the logbook says the run did, oldest first, as
    ///   `logbook/get_events` answers for the run's context.
    public func entries(
        for trace: AutomationTrace,
        logbook: [HADashboardValue] = []
    ) -> [AutomationTraceTimelineEntry] {
        var builder = Builder(timeline: self, trace: trace, logbook: logbook)
        return builder.build()
    }

    /// The shape of an action that decides how the timeline goes through what is under it: the
    /// part of the frontend's `getActionType` the timeline reads, in its order.
    enum Shape: Equatable {
        case choose
        case repeatLoop
        case ifThen
        case waitTemplate
        case waitForTrigger
        case sequence
        case parallel
        case other

        init(_ action: HADashboardValue?) {
            guard let object = action?.objectValue else {
                self = .other
                return
            }
            let has: (String) -> Bool = { object[$0] != nil }
            if has("delay") {
                self = .other
            } else if has("wait_template") {
                self = .waitTemplate
            } else if ["condition", "and", "or", "not"].contains(where: has) || has("event") {
                self = .other
            } else if has("device_id"), !has("trigger"), !has("condition") {
                self = .other
            } else if has("repeat") {
                self = .repeatLoop
            } else if has("choose") {
                self = .choose
            } else if has("if") {
                self = .ifThen
            } else if has("wait_for_trigger") {
                self = .waitForTrigger
            } else if has("variables") || has("stop") {
                self = .other
            } else if has("sequence") {
                self = .sequence
            } else if has("parallel") {
                self = .parallel
            } else {
                self = .other
            }
        }
    }

    /// The frontend's three renderers over one list of lines.
    private struct Builder {
        /// A new line of time is written when more than this passed (`SIGNIFICANT_TIME_CHANGE`).
        static let significantTimeChange: TimeInterval = 1
        /// How many logbook entries a line shows before folding the rest
        /// (`LOGBOOK_ENTRIES_BEFORE_FOLD`).
        static let logbookEntriesBeforeFold = 2

        let timeline: AutomationTraceTimeline
        let trace: AutomationTrace
        let keys: [String]
        let logbook: [HADashboardValue]
        var entries: [AutomationTraceTimelineEntry] = []
        var lastReportedTime: Date
        var logbookIndex: Int
        var pendingLogbook: [(Date, HADashboardValue)] = []

        init(timeline: AutomationTraceTimeline, trace: AutomationTrace, logbook: [HADashboardValue]) {
            self.timeline = timeline
            self.trace = trace
            self.keys = trace.paths
            self.logbook = logbook
            self.lastReportedTime = trace.summary.start
            // The entry that says the automation was triggered is the timeline's first line already.
            self.logbookIndex = logbook.first?["domain"]?.stringValue == "automation" ? 1 : 0
        }

        var strings: AutomationsTraceStrings {
            timeline.strings
        }

        mutating func build() -> [AutomationTraceTimelineEntry] {
            var index = 0
            while index < keys.count {
                index = renderItem(index)
            }
            while logbookIndex < logbook.count {
                maybeRenderLogbookItem()
            }
            flushLogbook()
            let summary = trace.summary
            let outcome = summary.outcome
            let icon: AutomationTraceTimelineIcon = switch outcome {
            case .stillRunning: .progressClock
            case .debugged: .progressWrench
            case .notTriggered: .circleOff
            case .finished: .circle
            default: .alertCircle
            }
            add(
                .footer,
                icon: icon,
                lines: [strings.footer(of: summary, time: summary.finish.map(timeline.formatTime) ?? "")],
                isError: outcome.isError,
                detail: outcome == .error ? summary.error : nil
            )
            return entries
        }

        // MARK: Lines

        mutating func add(
            _ kind: AutomationTraceTimelineEntryKind,
            icon: AutomationTraceTimelineIcon?,
            lines: [String],
            moreLines: [String] = [],
            isDisabled: Bool = false,
            isError: Bool = false,
            detail: String? = nil,
            child: AutomationTraceID? = nil
        ) {
            entries.append(AutomationTraceTimelineEntry(
                id: entries.count,
                kind: kind,
                icon: icon,
                lines: lines,
                moreLines: moreLines,
                isDisabled: isDisabled,
                isError: isError,
                detail: detail,
                child: child
            ))
        }

        mutating func renderEntry(
            _ path: String,
            _ description: String,
            icon: AutomationTraceTimelineIcon = .record,
            isDisabled: Bool = false,
            child: AutomationTraceID? = nil
        ) {
            add(.step(path: path), icon: icon, lines: [description], isDisabled: isDisabled, child: child)
        }

        // MARK: Time (`RenderedTimeTracker`)

        static func isSignificantTimeChange(_ first: Date, _ second: Date) -> Bool {
            abs(second.timeIntervalSince(first)) > significantTimeChange
        }

        mutating func renderTime(from: Date, to: Date) {
            add(.timePassed, icon: nil, lines: [strings.later(timeline.formatElapsed(from, to))])
            lastReportedTime = to
        }

        mutating func maybeRenderTime(_ timestamp: Date) {
            guard Self.isSignificantTimeChange(timestamp, lastReportedTime) else {
                lastReportedTime = timestamp
                return
            }
            renderTime(from: lastReportedTime, to: timestamp)
        }

        // MARK: Logbook (`LogbookRenderer`)

        static func date(of entry: HADashboardValue) -> Date {
            Date(timeIntervalSince1970: entry["when"]?.doubleValue ?? 0)
        }

        mutating func maybeRenderLogbookItem() {
            let entry = logbook[logbookIndex]
            logbookIndex += 1
            let entryDate = Self.date(of: entry)
            guard let previous = pendingLogbook.last?.0 else {
                pendingLogbook.append((entryDate, entry))
                return
            }
            // Too long after the one before: what is pending is written, then how long passed.
            if Self.isSignificantTimeChange(previous, entryDate) {
                renderLogbookEntries()
                renderTime(from: previous, to: entryDate)
            }
            pendingLogbook.append((entryDate, entry))
        }

        mutating func flushLogbook() {
            if !pendingLogbook.isEmpty {
                renderLogbookEntries()
            }
        }

        mutating func renderLogbookEntries() {
            guard let first = pendingLogbook.first, let last = pendingLogbook.last else {
                return
            }
            maybeRenderTime(first.0)
            let lines = pendingLogbook.map { logbookLine($0.1) }
            add(
                .logbook,
                icon: .circleOutline,
                lines: Array(lines.prefix(Self.logbookEntriesBeforeFold)),
                moreLines: Array(lines.dropFirst(Self.logbookEntriesBeforeFold))
            )
            lastReportedTime = last.0
            pendingLogbook = []
        }

        func logbookLine(_ entry: HADashboardValue) -> String {
            let name = entry["name"]?.stringValue ?? ""
            let entityId = entry["entity_id"]?.stringValue ?? ""
            let message = entry["message"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
                ?? strings.turned(entry["state"]?.stringValue ?? "")
            return "\(name) (\(entityId)) \(message)"
        }

        // MARK: Steps (`ActionRenderer`)

        func parts(_ path: String) -> [String] {
            path.components(separatedBy: "/")
        }

        func data(_ path: String) -> HADashboardValue? {
            (try? AutomationTracePath.data(in: trace.config, at: path)) ?? nil
        }

        func isDisabled(_ config: HADashboardValue?) -> Bool {
            config?["enabled"]?.boolValue == false
        }

        func alias(_ config: HADashboardValue?) -> String? {
            config?["alias"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        }

        func describe(_ config: HADashboardValue?, path: String) -> String {
            timeline.describe(config ?? .object([:]), AutomationTracePath.kind(of: path))
        }

        mutating func renderItem(_ index: Int, shape: Shape? = nil, allIterations: Bool = false) -> Int {
            let steps = trace.steps(at: keys[index])
            guard let first = steps.first else {
                return index + 1
            }
            guard allIterations else {
                return renderIteration(index, first, shape: shape)
            }
            var next = 0
            for step in steps {
                next = renderIteration(index, step, shape: shape)
            }
            return next
        }

        // The frontend's `_renderIteration`, branch for branch.
        // swiftlint:disable:next cyclomatic_complexity
        mutating func renderIteration(_ index: Int, _ step: AutomationTraceStep, shape forced: Shape?) -> Int {
            let path = step.path
            if AutomationTracePath.isTrigger(path) {
                return handleTrigger(index, step)
            }
            // What the logbook says happened before this step.
            while logbookIndex < logbook.count, Self.date(of: logbook[logbookIndex]) < step.timestamp {
                maybeRenderLogbookItem()
            }
            flushLogbook()
            maybeRenderTime(step.timestamp)

            let config: HADashboardValue?
            do {
                config = try AutomationTracePath.data(in: trace.config, at: path)
            } catch {
                renderEntry(path, strings.pathErrorMessage(path))
                return index + 1
            }
            let pathParts = parts(path)
            if pathParts.count != 2, forced == nil {
                renderEntry(path, path.replacingOccurrences(of: "/", with: " "))
                return index + 1
            }
            let shape = forced ?? Shape(config)
            switch shape {
            case .choose:
                return handleChoose(index)
            case .repeatLoop:
                return handleRepeat(index)
            case .ifThen:
                return handleIf(index)
            case .waitTemplate, .waitForTrigger:
                if config?["on_complete"] != nil || config?["on_timeout"] != nil {
                    return handleWait(index)
                }
            case .sequence:
                return handleSequence(index)
            case .parallel:
                return handleParallel(index)
            case .other:
                break
            }
            renderEntry(path, describe(config, path: path), isDisabled: isDisabled(config), child: step.child)
            var next = index + 1
            while next < keys.count, parts(keys[next]).count != pathParts.count {
                next += 1
            }
            return next
        }

        mutating func handleTrigger(_ index: Int, _ step: AutomationTraceStep) -> Int {
            let time = timeline.formatTime(step.timestamp)
            if trace.summary.isNotTriggered {
                renderEntry(step.path, strings.evaluatedNotTriggered(time), icon: .circleOff)
                return index + 1
            }
            let alias = step.changedVariables?["trigger"]?["alias"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
            renderEntry(
                step.path,
                strings.triggeredBy(alias, step.path == "trigger" ? nil : trace.summary.trigger ?? "", time),
                icon: .circle
            )
            return index + 1
        }

        mutating func handleChoose(_ index: Int) -> Int {
            let choosePath = keys[index]
            let startLevel = parts(choosePath).count
            let chooseStep = trace.steps(at: choosePath).first
            let choice = chooseStep?.result?["choice"]
            let defaultExecuted = choice == .string("default")
            let config = data(choosePath)
            let disabled = isDisabled(config)
            let name = alias(config) ?? strings.messageChoose
            if defaultExecuted {
                renderEntry(choosePath, strings.defaultActionExecuted(name), isDisabled: disabled)
            } else if chooseStep?.result != nil {
                let choiceText = choice?.stringValue ?? ""
                let choiceConfig = data("\(choosePath)/choose/\(choiceText)")
                let choiceName = choiceConfig.map { config in
                    alias(config) ?? strings.optionExecuted((choice?.intValue ?? 0) + 1)
                } ?? strings.messageError(chooseStep?.error ?? "")
                renderEntry(choosePath, "\(name): \(choiceName)", isDisabled: disabled)
            } else {
                renderEntry(choosePath, strings.noActionExecuted(name), isDisabled: disabled)
            }

            var next = index + 1
            // Over the conditions.
            while next < keys.count {
                let pathParts = parts(keys[next])
                if pathParts.count <= startLevel {
                    return next
                }
                let part: (Int) -> String? = { pathParts.indices.contains($0) ? pathParts[$0] : nil }
                if defaultExecuted && part(startLevel + 1) == "default"
                    || !defaultExecuted && part(startLevel + 3) == "sequence" {
                    break
                }
                next += 1
            }
            // The choice taken.
            while next < keys.count {
                let path = keys[next]
                if parts(path).count <= startLevel {
                    return next
                }
                next = renderItem(next, shape: Shape(data(path)))
            }
            return next
        }

        mutating func handleRepeat(_ index: Int) -> Int {
            let repeatPath = keys[index]
            let startLevel = parts(repeatPath).count
            let config = data(repeatPath)
            renderEntry(repeatPath, alias(config) ?? describe(config, path: repeatPath), isDisabled: isDisabled(config))
            var next = index + 1
            while next < keys.count {
                let path = keys[next]
                if parts(path).count <= startLevel {
                    return next
                }
                next = renderItem(next, shape: Shape(data(path)), allIterations: true)
                // The frontend's loop steps once more after each item.
                next += 1
            }
            return next
        }

        mutating func handleIf(_ index: Int) -> Int {
            let ifPath = keys[index]
            let startLevel = parts(ifPath).count
            let ifStep = trace.steps(at: ifPath).first
            let config = data(ifPath)
            let disabled = isDisabled(config)
            let name = alias(config) ?? strings.messageIf
            if let choice = ifStep?.result?["choice"]?.stringValue, !choice.isEmpty {
                let choiceConfig = data("\(ifPath)/\(choice)/")
                let choiceName = choiceConfig.map { config in
                    alias(config) ?? strings.actionExecuted(choice)
                } ?? strings.messageError(ifStep?.error ?? "")
                renderEntry(ifPath, "\(name): \(choiceName)", isDisabled: disabled)
            } else {
                renderEntry(ifPath, strings.noActionExecuted(name), isDisabled: disabled)
            }
            var next = index + 1
            while next < keys.count {
                let path = keys[next]
                let pathParts = parts(path)
                if pathParts.count <= startLevel {
                    return next
                }
                // Over the conditions.
                let isCondition = pathParts.indices.contains(startLevel + 1) && pathParts[startLevel + 1] == "condition"
                if !isCondition, pathParts.count >= startLevel + 2 {
                    next = renderItem(next, shape: Shape(data(path)))
                }
                // The frontend's loop steps once more after each item.
                next += 1
            }
            return next
        }

        mutating func handleWait(_ index: Int) -> Int {
            let waitPath = keys[index]
            let startLevel = parts(waitPath).count
            let waitStep = trace.steps(at: waitPath).first
            let config = data(waitPath)
            let name = alias(config) ?? describe(config, path: waitPath)
            let slot = AutomationTracePath.waitTakenSlot(action: config ?? .object([:]), result: waitStep?.result)
            let taken: String? = switch slot {
            case "on_complete": strings.waitOnComplete
            case "on_timeout": strings.waitOnTimeout
            default: nil
            }
            renderEntry(waitPath, taken.map { "\(name): \($0)" } ?? name, isDisabled: isDisabled(config))
            var next = index + 1
            while next < keys.count {
                let path = keys[next]
                let pathParts = parts(path)
                if pathParts.count <= startLevel {
                    return next
                }
                if !["on_complete", "on_timeout"].contains(pathParts[startLevel]) {
                    next += 1
                    continue
                }
                next = renderItem(next, shape: Shape(data(path)))
            }
            return next
        }

        mutating func handleSequence(_ index: Int) -> Int {
            let sequencePath = keys[index]
            let config = data(sequencePath)
            renderEntry(
                sequencePath,
                alias(config) ?? describe(config, path: sequencePath),
                isDisabled: isDisabled(config)
            )
            var next = index + 1
            while next < keys.count {
                _ = renderItem(next, shape: Shape(data(keys[next])))
                next += 1
            }
            return next
        }

        mutating func handleParallel(_ index: Int) -> Int {
            let parallelPath = keys[index]
            let startLevel = parts(parallelPath).count
            let config = data(parallelPath)
            renderEntry(
                parallelPath,
                alias(config) ?? strings.executeInParallel,
                isDisabled: isDisabled(config)
            )
            var next = index + 1
            while next < keys.count {
                let path = keys[next]
                if parts(path).count <= startLevel {
                    return next
                }
                next = renderItem(next, shape: Shape(data(path)))
                // The frontend's loop steps once more after each item.
                next += 1
            }
            return next
        }
    }
}
