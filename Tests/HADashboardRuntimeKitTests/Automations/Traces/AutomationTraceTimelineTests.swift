import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A run's timeline, against what the frontend's `hat-trace-timeline` writes for the same trace.
struct AutomationTraceTimelineTests {
    private static let start = Date(timeIntervalSince1970: 1_797_847_200)

    /// What stands for the editors' descriptions: the action's name, or the condition's type.
    private static func describe(_ value: HADashboardValue, _ kind: AutomationElementKind) -> String {
        if let action = value["action"]?.stringValue {
            return action
        }
        if let condition = value["condition"]?.stringValue {
            return "\(condition) condition"
        }
        return (value.objectValue?.keys.sorted().first).map { "\(kind.rawValue): \($0)" } ?? kind.rawValue
    }

    private var timeline: AutomationTraceTimeline {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "HH:mm:ss"
        return AutomationTraceTimeline(
            describe: Self.describe,
            formatTime: { formatter.string(from: $0) },
            formatElapsed: { "\(Int($1.timeIntervalSince($0).rounded())) seconds" }
        )
    }

    /// A run of a script made of steps at a few milliseconds from each other, in the order given.
    private func trace(
        _ sequence: HADashboardValue,
        steps: [(path: String, result: HADashboardValue?)],
        execution: String? = "finished",
        state: String = "stopped",
        error: String? = nil
    ) -> AutomationTrace {
        var byPath: [String: [AutomationTraceStep]] = [:]
        for (index, step) in steps.enumerated() {
            byPath[step.path, default: []].append(AutomationTraceStep(
                path: step.path,
                timestamp: Self.start.addingTimeInterval(Double(index + 1) / 1000),
                result: step.result
            ))
        }
        return AutomationTrace(
            summary: AutomationTraceSummary(
                domain: .script,
                itemId: "goodnight",
                runId: "run",
                state: AutomationTraceState(state),
                execution: execution.map(AutomationTraceExecution.init),
                executionReason: execution,
                start: Self.start,
                finish: state == "running" ? nil : Self.start.addingTimeInterval(0.5),
                error: error
            ),
            steps: byPath,
            config: ["sequence": sequence]
        )
    }

    private func lines(_ trace: AutomationTrace, logbook: [HADashboardValue] = []) -> [String] {
        timeline.entries(for: trace, logbook: logbook).map { entry in
            entry.lines.joined(separator: " | ") + (entry.isDisabled ? " (disabled)" : "")
        }
    }

    // MARK: Real traces

    @Test func aRunStoppedByItsConditionSaysSo() throws {
        let trace = try #require(AutomationTrace(AutomationTraceFixtures.failedConditions))
        let entries = timeline.entries(for: trace)
        #expect(entries.map(\.lines) == [
            ["Triggered by the state of binary_sensor.front_door at 00:20:00"],
            // What is traced under the condition is part of its details, not a line.
            ["state condition"],
            ["Stopped because a condition failed at 00:20:00 (runtime: 0.00 seconds)"],
        ])
        #expect(entries.map(\.kind) == [.step(path: "trigger/0"), .step(path: "condition/0"), .footer])
        #expect(entries.map(\.icon) == [.circle, .record, .alertCircle])
        #expect(entries.map(\.id) == [0, 1, 2])
        #expect(entries.map(\.path) == ["trigger/0", "condition/0", nil])
        #expect(entries.allSatisfy { !$0.isError && !$0.isDisabled && $0.moreLines.isEmpty })
    }

    @Test func aRunThatFinishedListsItsActionAndWhatTheLogbookSays() throws {
        let trace = try #require(AutomationTrace(AutomationTraceFixtures.finished))
        let logbook: [HADashboardValue] = [
            [
                "name": "Cycle decorative lights", "message": "triggered by time pattern", "domain": "automation",
                "entity_id": "automation.cycle_decorative_lights", "when": 1_797_898_500.135265,
            ],
            [
                "name": "Decorative lights",
                "state": "on",
                "entity_id": "switch.decorative_lights",
                "when": 1_797_898_500.135969,
            ],
        ]
        let entries = timeline.entries(for: trace, logbook: logbook)
        #expect(entries.map(\.lines) == [
            ["Triggered by the time pattern at 00:15:00"],
            ["switch.toggle"],
            // The entry that says the automation was triggered is the first line already.
            ["Decorative lights (switch.decorative_lights) turned on"],
            ["Finished at 00:15:00 (runtime: 0.00 seconds)"],
        ])
        #expect(entries.map(\.icon) == [.circle, .record, .circleOutline, .circle])
        #expect(entries[2].kind == .logbook)
    }

    @Test func timeIsWrittenWhenMoreThanASecondPassed() throws {
        let trace = try #require(AutomationTrace(AutomationTraceFixtures.delayed))
        let entries = timeline.entries(for: trace)
        #expect(entries.map(\.lines) == [
            ["Triggered by the Home Assistant starting at 23:50:03"],
            ["action: delay"],
            ["5 seconds later"],
            ["device_tracker.see"],
            ["device_tracker.see"],
            ["device_tracker.see"],
            ["Finished at 23:50:08 (runtime: 5.00 seconds)"],
        ])
        #expect(entries[2].kind == .timePassed)
        #expect(entries[2].icon == nil)
    }

    // MARK: Triggers and endings

    @Test func aRunStartedByHandOrByANamedTriggerSaysSo() {
        let manual = trace([["action": "a.b"]], steps: [("trigger", nil), ("sequence/0", nil)])
        #expect(lines(manual).first == "Triggered manually at 10:00:00")
        var steps = ["trigger/0": [AutomationTraceStep(
            path: "trigger/0",
            timestamp: Self.start,
            changedVariables: ["trigger": ["alias": "Sunrise"]]
        )]]
        steps["action/0"] = [AutomationTraceStep(path: "action/0", timestamp: Self.start.addingTimeInterval(0.01))]
        let named = AutomationTrace(
            summary: AutomationTraceSummary(
                domain: .automation, itemId: "1", runId: "r", state: .stopped, execution: .finished,
                start: Self.start, finish: Self.start.addingTimeInterval(1.234), trigger: "sun"
            ),
            steps: steps,
            config: ["actions": [["action": "a.b"]]]
        )
        #expect(lines(named) == [
            "Sunrise triggered by the sun at 10:00:00", "a.b", "Finished at 10:00:01 (runtime: 1.23 seconds)",
        ])
    }

    @Test func aTriggerThatDidNotFireSaysSo() {
        let trace = AutomationTrace(
            summary: AutomationTraceSummary(
                domain: .automation, itemId: "1", runId: "r", state: .stopped, execution: .notTriggered,
                start: Self.start, finish: Self.start, isNotTriggered: true
            ),
            steps: ["trigger/0": [AutomationTraceStep(path: "trigger/0", timestamp: Self.start)]],
            config: ["triggers": [["trigger": "state"]]]
        )
        let entries = timeline.entries(for: trace)
        #expect(entries.map(\.lines) == [
            ["Evaluated a change at 10:00:00"],
            ["Did not trigger at 10:00:00. Select the trigger step details to see why."],
        ])
        #expect(entries.map(\.icon) == [.circleOff, .circleOff])
    }

    @Test func theLastLineSaysHowTheRunEnded() {
        func footer(
            _ execution: String?,
            state: String = "stopped",
            error: String? = nil
        ) -> AutomationTraceTimelineEntry? {
            timeline.entries(for: trace([], steps: [], execution: execution, state: state, error: error)).last
        }
        #expect(footer(nil, state: "running")?.lines == ["Still running"])
        #expect(footer(nil, state: "running")?.icon == .progressClock)
        #expect(footer("finished", state: "debugged")?.lines == ["Debugged"])
        #expect(footer("finished", state: "debugged")?.icon == .progressWrench)
        #expect(footer("aborted")?.lines == ["Aborted at 10:00:00 (runtime: 0.50 seconds)"])
        #expect(footer("aborted")?.icon == .alertCircle)
        #expect(footer("cancelled")?.lines == ["Cancelled at 10:00:00 (runtime: 0.50 seconds)"])
        #expect(footer("failed_single")?.lines == [
            "Stopped because only a single execution is allowed at 10:00:00 (runtime: 0.50 seconds)",
        ])
        #expect(footer("failed_max_runs")?.lines == [
            "Stopped because maximum number of parallel runs reached at 10:00:00 (runtime: 0.50 seconds)",
        ])
        let error = footer("error", error: "Entity not found")
        #expect(error?.lines == ["Stopped because an error was encountered at 10:00:00 (runtime: 0.50 seconds)"])
        #expect(error?.detail == "Entity not found")
        #expect(error?.isError == true)
        let unknown = footer("disallowed_recursion_detected")
        #expect(unknown?.lines == [
            "Stopped because of unknown reason disallowed_recursion_detected at 10:00:00 (runtime: 0.50 seconds)",
        ])
        #expect(unknown?.isError == true)
        #expect(footer("failed_single")?.isError == false)
    }

    // MARK: Steps with steps under them

    @Test func aChooseSaysWhichOptionRan() {
        let choose: HADashboardValue = [
            "choose": [
                ["conditions": ["{{ a }}"], "sequence": [["action": "a.one"]]],
                ["alias": "Evening", "conditions": ["{{ b }}"], "sequence": [["action": "a.two"]]],
            ],
            "default": [["action": "a.default"]],
        ]
        let first = trace([choose], steps: [
            ("sequence/0", ["choice": 0]), ("sequence/0/choose/0", ["result": true]),
            ("sequence/0/choose/0/conditions/0", ["result": true]), ("sequence/0/choose/0/sequence/0", nil),
        ])
        #expect(lines(first).dropLast() == ["Choose: Option 1 executed"])
        let named = trace([choose], steps: [("sequence/0", ["choice": 1])])
        #expect(lines(named).dropLast() == ["Choose: Evening"])
        let byDefault = trace([choose], steps: [("sequence/0", ["choice": "default"]), ("sequence/0/default/0", nil)])
        #expect(lines(byDefault).dropLast() == ["Choose: Default action executed"])
        let none = trace([choose.merging(["alias": "Pick"])], steps: [("sequence/0", nil)])
        #expect(lines(none).dropLast() == ["Pick: No action executed"])
        let missing = trace([choose], steps: [("sequence/0", ["choice": 7])])
        #expect(lines(missing).dropLast() == ["Choose: Error: "])
    }

    @Test func anIfSaysWhichBranchRanAndItsFirstStep() {
        let ifThen: HADashboardValue = [
            "if": [["condition": "state"]],
            "then": [["action": "a.then"]],
            "else": [["alias": "Otherwise", "action": "a.else"]],
        ]
        let then = trace([ifThen], steps: [
            ("sequence/0", ["choice": "then"]), ("sequence/0/if/condition/0", ["result": true]),
            ("sequence/0/then/0", nil),
        ])
        #expect(lines(then).dropLast() == ["If: then action executed", "a.then"])
        let otherwise = trace([ifThen], steps: [("sequence/0", ["choice": "else"]), ("sequence/0/else/0", nil)])
        #expect(lines(otherwise).dropLast() == ["If: Otherwise", "a.else"])
        let neither = trace([ifThen.merging(["enabled": false])], steps: [("sequence/0", nil)])
        #expect(lines(neither).dropLast() == ["If: No action executed (disabled)"])
    }

    @Test func aRepeatListsEveryTurn() {
        let loop: HADashboardValue = ["repeat": ["count": 2, "sequence": [["action": "a.turn"]]]]
        let run = trace([loop], steps: [
            ("sequence/0", nil), ("sequence/0/repeat/sequence/0", nil), ("sequence/0/repeat/sequence/0", nil),
        ])
        #expect(lines(run).dropLast() == ["action: repeat", "a.turn", "a.turn"])
        let named = trace([loop.merging(["alias": "Twice"])], steps: [("sequence/0", nil)])
        #expect(lines(named).dropLast() == ["Twice"])
    }

    @Test func aParallelAndASequenceListWhatIsUnderThem() {
        let parallel: HADashboardValue = ["parallel": [["action": "a.left"], ["action": "a.right"]]]
        let both = trace([parallel], steps: [("sequence/0", nil), ("sequence/0/parallel/0/sequence/0", nil)])
        #expect(lines(both).dropLast() == ["Execute in parallel", "a.left"])
        let sequence: HADashboardValue = [
            "alias": "In order",
            "sequence": [["action": "a.first"], ["action": "a.second"]],
        ]
        let ordered = trace([sequence], steps: [
            ("sequence/0", nil), ("sequence/0/sequence/0", nil), ("sequence/0/sequence/1", nil),
        ])
        #expect(lines(ordered).dropLast() == ["In order", "a.first", "a.second"])
    }

    @Test func aWaitWithBranchesSaysWhichItTook() {
        let wait: HADashboardValue = [
            "wait_template": "{{ x }}", "on_timeout": [["action": "a.late"]], "on_complete": [["action": "a.done"]],
        ]
        let late = trace([wait], steps: [
            ("sequence/0", ["wait": ["completed": false, "remaining": 0]]), ("sequence/0/on_timeout/0", nil),
        ])
        #expect(lines(late).dropLast() == ["action: on_complete: On timeout", "a.late"])
        let done = trace([wait.merging(["alias": "Until home"])], steps: [
            ("sequence/0", ["wait": ["completed": true, "remaining": 5]]), ("sequence/0/on_complete/0", nil),
        ])
        #expect(lines(done).dropLast() == ["Until home: On complete", "a.done"])
        // A wait without branches is a step like another.
        let plain = trace([["wait_template": "{{ x }}"]], steps: [("sequence/0", ["wait": ["completed": true]])])
        #expect(lines(plain).dropLast() == ["action: wait_template"])
    }

    @Test func aDisabledStepAndAChildRunAreMarked() {
        var steps = ["sequence/0": [AutomationTraceStep(
            path: "sequence/0",
            timestamp: Self.start.addingTimeInterval(0.001),
            child: AutomationTraceID(domain: .script, itemId: "bedtime", runId: "child")
        )]]
        steps["sequence/1"] = [AutomationTraceStep(path: "sequence/1", timestamp: Self.start.addingTimeInterval(0.002))]
        let run = AutomationTrace(
            summary: AutomationTraceSummary(
                domain: .script,
                itemId: "goodnight",
                runId: "r",
                state: .running,
                start: Self.start
            ),
            steps: steps,
            config: ["sequence": [["action": "script.bedtime"], ["action": "a.off", "enabled": false]]]
        )
        let entries = timeline.entries(for: run)
        #expect(entries.map(\.lines) == [["script.bedtime"], ["a.off"], ["Still running"]])
        #expect(entries[0].child == AutomationTraceID(domain: .script, itemId: "bedtime", runId: "child"))
        #expect(entries.map(\.isDisabled) == [false, true, false])
    }

    @Test func aPathThatCannotBeReadSaysSo() {
        let run = trace([], steps: [("sequence/3", nil), ("action/1", nil)])
        #expect(lines(run).dropLast() == [
            // Nothing is written there: the step is described from nothing.
            "action",
            "Unable to extract path action/1. Download trace and report as bug.",
        ])
    }

    // MARK: The logbook

    @Test func logbookEntriesAreGroupedAndFolded() {
        let entry: (String, Double, String?) -> HADashboardValue = { name, offset, message in
            var value: [String: HADashboardValue] = [
                "name": .string(name), "entity_id": .string("light.\(name.lowercased())"), "state": "on",
                "when": .number(Self.start.timeIntervalSince1970 + offset),
            ]
            value["message"] = message.map(HADashboardValue.string)
            return .object(value)
        }
        var steps = ["sequence/0": [AutomationTraceStep(
            path: "sequence/0",
            timestamp: Self.start.addingTimeInterval(0.001)
        )]]
        steps["sequence/1"] = [AutomationTraceStep(path: "sequence/1", timestamp: Self.start.addingTimeInterval(10))]
        let run = AutomationTrace(
            summary: AutomationTraceSummary(
                domain: .script, itemId: "goodnight", runId: "r", state: .stopped, execution: .finished,
                start: Self.start, finish: Self.start.addingTimeInterval(20)
            ),
            steps: steps,
            config: ["sequence": [["action": "a.one"], ["action": "a.two"]]]
        )
        let entries = timeline.entries(for: run, logbook: [
            entry("Hall", 0.1, nil), entry("Kitchen", 0.2, "was dimmed"), entry("Porch", 0.3, nil),
            entry("Attic", 5, nil), entry("Garden", 15, nil),
        ])
        #expect(entries.map(\.lines) == [
            ["a.one"],
            ["Hall (light.hall) turned on", "Kitchen (light.kitchen) was dimmed"],
            ["5 seconds later"],
            ["Attic (light.attic) turned on"],
            ["5 seconds later"],
            ["a.two"],
            ["5 seconds later"],
            ["Garden (light.garden) turned on"],
            ["Finished at 10:00:20 (runtime: 20.00 seconds)"],
        ])
        #expect(entries[1].moreLines == ["Porch (light.porch) turned on"])
        #expect(entries[1].kind == .logbook)
        #expect(AutomationsTraceStrings().showMoreItems(1) == "Show 1 more item")
        #expect(AutomationsTraceStrings().showMoreItems(3) == "Show 3 more items")
    }

    @Test func theRunsOwnEntriesAreToldFromTheOthers() throws {
        let trace = try #require(AutomationTrace(AutomationTraceFixtures.finished))
        let own: HADashboardValue = [
            "name": "Cycle decorative lights", "domain": "automation", "context_id": "01MADHKY16HBA5ABJKX93DC8WA",
            "entity_id": "automation.cycle_decorative_lights", "when": 1_797_898_500.135265,
        ]
        let caused: HADashboardValue = [
            "state": "on", "entity_id": "switch.decorative_lights", "when": 1_797_898_500.135969,
            "context_entity_id": "automation.cycle_decorative_lights",
        ]
        let other: HADashboardValue = ["state": "off", "entity_id": "light.hall", "when": 1_797_898_500.14]
        let otherRun: HADashboardValue = [
            "domain": "automation", "context_id": "another", "run_id": "another",
            "context_entity_id": "automation.cycle_decorative_lights", "when": 1_797_898_500.2,
        ]
        // Newest first, as the logbook is read.
        let read = [otherRun, other, caused, own]
        #expect(AutomationTraceLogbook.entries(
            of: trace,
            entityId: "automation.cycle_decorative_lights",
            in: read
        ) == [own, caused])
        #expect(AutomationTraceLogbook.entries(of: trace, entityId: nil, in: read) == [own])
        let interval = AutomationTraceLogbook.interval(of: trace.summary)
        #expect(interval.start == trace.summary.start)
        #expect(abs(interval.duration - 1.001_227) < 0.000_01)
        // What happened from a step to the next; everything after the last.
        #expect(AutomationTraceLogbook.entries(of: trace, at: "trigger/0", in: [own, caused]) == [own])
        #expect(AutomationTraceLogbook.entries(of: trace, at: "action/0", in: [own, caused]) == [caused])
        #expect(AutomationTraceLogbook.entries(of: trace, at: "action/4", in: [own, caused]) == nil)
    }

    @Test func theWordsOfTheRunPickerFollowTheOutcome() {
        let strings = AutomationsTraceStrings()
        func run(_ execution: String?, state: String = "stopped", error: String? = nil, notTriggered: Bool = false)
            -> AutomationTraceSummary {
            AutomationTraceSummary(
                domain: .automation, itemId: "1", runId: "r", state: AutomationTraceState(state),
                execution: execution.map(AutomationTraceExecution.init), executionReason: execution,
                start: Self.start, finish: Self.start.addingTimeInterval(2.5), error: error,
                isNotTriggered: notTriggered
            )
        }
        #expect(strings.pickerDescription(of: run(nil, state: "running")) == "Still running")
        #expect(strings.pickerDescription(of: run("finished", state: "debugged")) == "Debugged")
        #expect(strings.pickerDescription(of: run("not_triggered", notTriggered: true)) == "Did not trigger")
        #expect(strings.pickerDescription(of: run("finished")) == "Finished (runtime: 2.50s)")
        #expect(strings.pickerDescription(of: run("aborted")) == "Aborted (runtime: 2.50s)")
        #expect(strings.pickerDescription(of: run("cancelled")) == "Cancelled (runtime: 2.50s)")
        #expect(strings.pickerDescription(of: run("failed_conditions")) == "Stopped because a condition failed")
        #expect(strings.pickerDescription(of: run("failed_single"))
            == "Stopped because only a single execution is allowed")
        #expect(strings.pickerDescription(of: run("failed_max_runs"))
            == "Stopped because maximum number of parallel runs reached")
        #expect(strings.pickerDescription(of: run("error", error: "Boom")) == "Stopped on error: Boom (runtime: 2.50s)")
        #expect(strings.pickerDescription(of: run("made_up")) == "Stopped for an unknown reason (runtime: 2.50s)")
        #expect(strings.logbookNote(.script) == "Not all shown activity might be related to this script.")
        #expect(strings.logbookNote(.automation) == "Not all shown activity might be related to this automation.")
        #expect(strings.tabConfig(.automation) == "Automation config")
        #expect(strings.tabConfig(.script) == "Script config")
        #expect(strings.edit(.automation) == "Edit automation")
        #expect(strings.edit(.script) == "Edit script")
    }
}
