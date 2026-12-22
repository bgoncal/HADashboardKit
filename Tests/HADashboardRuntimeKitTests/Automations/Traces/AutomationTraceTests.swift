import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Runs as `trace/list` and `trace/get` answer them, against the frontend's `data/trace.ts`.
struct AutomationTraceTests {
    @Test func theRunsAreListedNewestFirst() {
        let runs = AutomationTraceSummary.list(from: AutomationTraceFixtures.list)
        #expect(runs.count == 5)
        #expect(runs.first?.runId == "6d369d2987cb74c0e77375297c3d600e")
        #expect(runs.last?.runId == "929f5644e8e6d1e3196d0055636f472e")
        #expect(runs.map(\.start) == runs.map(\.start).sorted(by: >))
        #expect(AutomationTraceSummary.list(from: .null).isEmpty)
    }

    @Test func aRunIsRead() throws {
        let run = try #require(AutomationTraceSummary.list(from: AutomationTraceFixtures.list).first)
        #expect(run.domain == .automation)
        #expect(run.itemId == "1700000000001")
        #expect(run.state == .stopped)
        #expect(run.execution == .failedConditions)
        #expect(run.executionReason == "failed_conditions")
        #expect(run.lastStep == "condition/0/entity_id/0")
        #expect(run.trigger == "state of binary_sensor.front_door")
        #expect(run.error == nil)
        #expect(!run.isNotTriggered)
        #expect(run.outcome == .failedConditions)
        #expect(run.runtime == "0.00")
        #expect(run.traceId == AutomationTraceID(
            domain: .automation,
            itemId: "1700000000001",
            runId: "6d369d2987cb74c0e77375297c3d600e"
        ))
        // To the microsecond.
        let finish = try #require(run.finish)
        #expect(abs(finish.timeIntervalSince(run.start) - 0.00028) < 0.000_01)
    }

    @Test func aRunStillGoingHasNoEndAndNoReason() throws {
        let run = try #require(AutomationTraceSummary([
            "run_id": "r", "state": "running", "script_execution": .null, "domain": "script", "item_id": "goodnight",
            "timestamp": ["start": "2026-12-21T10:00:00.000000+00:00", "finish": .null],
        ]))
        #expect(run.state == .running)
        #expect(run.execution == nil)
        #expect(run.finish == nil)
        #expect(run.runtime == nil)
        #expect(run.outcome == .stillRunning)
        #expect(run.domain == .script)
        #expect(AutomationTraceSummary(["state": "running"]) == nil)
    }

    @Test func theOutcomeFollowsTheFrontendsOrder() {
        func outcome(_ state: String, _ execution: String?, notTriggered: Bool = false) -> AutomationTraceOutcome {
            AutomationTraceOutcome(
                state: AutomationTraceState(state),
                isNotTriggered: notTriggered,
                execution: execution.map(AutomationTraceExecution.init)
            )
        }
        #expect(outcome("running", nil) == .stillRunning)
        #expect(outcome("debugged", "finished") == .debugged)
        #expect(outcome("stopped", "not_triggered", notTriggered: true) == .notTriggered)
        #expect(outcome("stopped", "finished") == .finished)
        #expect(outcome("stopped", "aborted") == .aborted)
        #expect(outcome("stopped", "cancelled") == .cancelled)
        #expect(outcome("stopped", "failed_conditions") == .failedConditions)
        #expect(outcome("stopped", "failed_single") == .failedSingle)
        #expect(outcome("stopped", "failed_max_runs") == .failedMaxRuns)
        #expect(outcome("stopped", "error") == .error)
        #expect(outcome("stopped", "disallowed_recursion_detected") == .unknownReason)
        #expect(outcome("stopped", "made_up") == .unknownReason)
        #expect(outcome("stopped", nil) == .unknownReason)
        #expect(AutomationTraceOutcome.error.isError)
        #expect(AutomationTraceOutcome.unknownReason.isError)
        #expect(!AutomationTraceOutcome.failedConditions.isError)
    }

    @Test func theVocabulariesAreTheServers() {
        #expect(AutomationTraceState.allCases.map(\.rawValue) == ["running", "stopped", "debugged", "unknown"])
        #expect(AutomationTraceState("paused") == .unknown)
        #expect(AutomationTraceState(nil) == .unknown)
        #expect(AutomationTraceExecution.allCases.map(\.rawValue) == [
            "failed_conditions", "failed_single", "failed_max_runs", "finished", "aborted", "error", "cancelled",
            "not_triggered", "disallowed_recursion_detected", "unknown",
        ])
        #expect(AutomationTraceExecution("made_up") == .unknown)
        #expect(AutomationTraceTimelineIcon.allCases.map(\.rawValue) == [
            "circle", "circleOff", "record", "circleOutline", "progressClock", "progressWrench", "alertCircle",
        ])
        #expect(AutomationTraceOutcome.allCases.count == 11)
    }

    @Test func aTraceIsReadWithItsStepsInTheOrderTheyRan() throws {
        let trace = try #require(AutomationTrace(AutomationTraceFixtures.failedConditions))
        #expect(trace.summary.runId == "6d369d2987cb74c0e77375297c3d600e")
        #expect(trace.paths == ["trigger/0", "condition/0", "condition/0/entity_id/0"])
        #expect(trace.triggerPath == "trigger/0")
        #expect(trace.contextId == "01MADHX3A3S9QBVJ2XNHYGV6N1")
        #expect(trace.blueprintInputs == nil)
        #expect(trace.config["alias"] == "Front door opened")
        let condition = try #require(trace.steps(at: "condition/0/entity_id/0").first)
        #expect(condition.result == ["result": false, "state": "off", "wanted_state": "on"])
        #expect(condition.changedVariables == nil)
        #expect(condition.error == nil)
        #expect(trace.steps(at: "action/0").isEmpty)
        let trigger = try #require(trace.steps(at: "trigger/0").first)
        #expect(trigger.changedVariables?["trigger"]?["description"] == "state of binary_sensor.front_door")

        let delayed = try #require(AutomationTrace(AutomationTraceFixtures.delayed))
        #expect(delayed.paths == ["trigger/0", "action/0", "action/1", "action/2", "action/3"])
        #expect(delayed.steps(at: "action/0").first?.result == ["delay": 5, "done": true])
        #expect(AutomationTrace(["trace": [:]]) == nil)
    }

    @Test func stepsOfTheSameMomentAreOrderedByTheirPaths() {
        #expect(AutomationTrace.isOrdered("trigger/0", before: "condition/0"))
        #expect(AutomationTrace.isOrdered("condition/1", before: "action/0"))
        #expect(!AutomationTrace.isOrdered("action/0", before: "trigger"))
        #expect(AutomationTrace.isOrdered("action/2", before: "action/10"))
        #expect(AutomationTrace.isOrdered("action/0", before: "action/0/choose/0"))
        #expect(!AutomationTrace.isOrdered("action/0/choose/0", before: "action/0"))
        #expect(AutomationTrace.isOrdered("sequence/0/else/0", before: "sequence/0/then/0"))
        let moment = Date(timeIntervalSince1970: 1_800_000_000)
        let step: (String, TimeInterval) -> AutomationTraceStep = { path, offset in
            AutomationTraceStep(path: path, timestamp: moment.addingTimeInterval(offset))
        }
        #expect(AutomationTrace.ordered([
            "action/1": [step("action/1", 2)],
            "action/0/choose/0": [step("action/0/choose/0", 1)],
            "action/0": [step("action/0", 1)],
            "trigger/0": [step("trigger/0", 1)],
            // A path a repeat ran again later keeps the place of its first run.
            "action/0/repeat/sequence/0": [step("action/0/repeat/sequence/0", 1.5), step("x", 9)],
        ]) == ["trigger/0", "action/0", "action/0/choose/0", "action/0/repeat/sequence/0", "action/1"])
    }

    @Test func aStepKeepsWhatElseTheServerWroteAndItsChild() throws {
        let step = try #require(AutomationTraceStep([
            "path": "action/0",
            "timestamp": "2026-12-21T10:00:00.250000+00:00",
            "error": "Boom",
            "template_errors": ["undefined variable"],
            "changed_variables": ["repeat": ["index": 7]],
            "result": ["enabled": false],
            "child_id": ["domain": "script", "item_id": "goodnight", "run_id": "abc"],
            "limit": 3,
        ], path: "action/0"))
        #expect(step.error == "Boom")
        #expect(step.templateErrors == ["undefined variable"])
        #expect(step.isDisabled)
        #expect(step.iteration(at: 0) == 7)
        #expect(step.rest == ["limit": 3])
        #expect(step.child == AutomationTraceID(domain: .script, itemId: "goodnight", runId: "abc"))
        #expect(step.child?.route == .scriptTrace(id: "goodnight", runId: "abc"))
        #expect(AutomationTraceID(domain: .automation, itemId: "1", runId: "r").route
            == .automationTrace(id: "1", runId: "r"))
        #expect(AutomationTraceID(domain: .unknown, itemId: "1", runId: "r").route == nil)
        #expect(AutomationTraceID(["domain": "script"]) == nil)
        let plain = try #require(AutomationTraceStep(["timestamp": "2026-12-21T10:00:00+00:00"], path: "action/1"))
        #expect(plain.path == "action/1")
        #expect(plain.iteration(at: 2) == 3)
        #expect(!plain.isDisabled)
        #expect(plain.rest == nil)
        #expect(AutomationTraceStep(["path": "action/1"], path: "action/1") == nil)
    }

    @Test func momentsAreReadToTheMicrosecond() throws {
        let first = try #require(AutomationTraceDate.date("2026-12-22T00:20:00.451171+00:00"))
        let second = try #require(AutomationTraceDate.date("2026-12-22T00:20:00.451242+00:00"))
        #expect(second > first)
        #expect(abs(second.timeIntervalSince(first) - 0.000_071) < 0.000_005)
        let whole = try #require(AutomationTraceDate.date("2026-12-22T01:20:00+01:00"))
        #expect(abs(first.timeIntervalSince(whole) - 0.451_171) < 0.000_005)
        #expect(AutomationTraceDate.date("yesterday") == nil)
        #expect(AutomationTraceDate.date(HADashboardValue.null) == nil)
    }
}
