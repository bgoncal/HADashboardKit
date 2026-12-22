import Foundation

/// The words of the traces of automations and scripts. English by default, as the frontend writes
/// them (`ui.panel.config.automation.trace.*`, `ui.panel.config.script.trace.*`).
public struct AutomationsTraceStrings: Sendable {
    /// `trace.refresh`.
    public var refresh = "Refresh"
    /// `trace.select_trace`.
    public var selectTrace = "Select trace"
    /// `trace.edit_automation`.
    public var editAutomation = "Edit automation"
    /// `script.trace.edit_script`.
    public var editScript = "Edit script"
    /// `trace.older_trace`.
    public var olderTrace = "Older trace"
    /// `trace.newer_trace`.
    public var newerTrace = "Newer trace"
    /// `trace.no_traces_found`.
    public var noTracesFound = "No traces found"
    /// `trace.trace_no_longer_available`.
    public var traceNoLongerAvailable = "Chosen trace is no longer available"
    /// `ui.common.loading`.
    public var loading = "Loading"
    /// `ui.common.menu`.
    public var menu = "Menu"
    /// `automation.editor.show_info`.
    public var showInfo = "More info"
    /// What the page says when the server could not be asked for the runs.
    public var loadFailed = "The traces could not be loaded."

    // MARK: Tabs (`trace.tabs.*`)

    public var tabDetails = "Step details"
    public var tabTimeline = "Trace timeline"
    public var tabLogbook = "Related activity"
    public var tabAutomationConfig = "Automation config"
    public var tabScriptConfig = "Script config"
    public var tabStepConfig = "Step config"
    public var tabChangedVariables = "Changed variables"
    public var tabBlueprintConfig = "Blueprint config"
    /// The title of the list a step is picked from: the frontend picks one on its graph.
    public var step = "Step"

    // MARK: A step's details (`trace.path.*`)

    /// `path.choose`, said of the timeline, where a step is picked here.
    public var pathChoose = "Select a step for more information."
    public var pathDefaultActionExecuted = "The default action was executed because no options matched."
    public var pathNoFurtherExecution = "This step was not executed and so no further trace information is "
        + "available."
    public var pathDisabledStep = "This step was disabled and skipped during execution so no further trace "
        + "information is available."
    public var pathIteration: @Sendable (_ number: Int) -> String = { "Iteration \($0)" }
    public var pathExecuted: @Sendable (_ time: String) -> String = { "Executed: \($0)" }
    public var pathViewChildTrace: @Sendable (_ name: String) -> String = { "View trace of \($0)" }
    /// `ui.components.logbook.view_trace`.
    public var pathViewChildTraceUnnamed = "View trace"
    public var pathError: @Sendable (_ error: String) -> String = { "Error: \($0)" }
    public var pathTemplateErrors = "Template errors:"
    public var pathResult = "Result:"
    public var pathStepNotExecuted = "This step was not executed."
    public var pathNotTriggered = "This trigger evaluated a relevant change but did not trigger the automation. "
        + "The reason is shown in the result below."
    public var pathNoLogbookEntries = "No activity found for this step."
    public var pathNoVariablesChanged = "No variables changed"
    public var pathUnableToFindConfig = "Unable to find config"
    /// What a step's details write before the entity a condition's step checked.
    public var pathEntity: @Sendable (_ entityId: String) -> String = { "entity: \($0)" }
    /// `automation.editor.actions.type.choose.option`.
    public var chooseOption: @Sendable (_ number: String) -> String = { "Option \($0)" }

    // MARK: The timeline (`trace.messages.*`)

    public var noActionExecuted: @Sendable (_ name: String) -> String = { "\($0): No action executed" }
    public var defaultActionExecuted: @Sendable (_ name: String) -> String = { "\($0): Default action executed" }
    public var actionExecuted: @Sendable (_ action: String) -> String = { "\($0) action executed" }
    public var optionExecuted: @Sendable (_ option: Int) -> String = { "Option \($0) executed" }
    public var messageError: @Sendable (_ error: String) -> String = { "Error: \($0)" }
    public var executeInParallel = "Execute in parallel"
    public var messageIf = "If"
    public var messageChoose = "Choose"
    public var stillRunning = "Still running"
    public var debugged = "Debugged"
    public var finished: @Sendable (_ time: String, _ runtime: String) -> String = {
        "Finished at \($0) (runtime: \($1) seconds)"
    }

    public var aborted: @Sendable (_ time: String, _ runtime: String) -> String = {
        "Aborted at \($0) (runtime: \($1) seconds)"
    }

    public var cancelled: @Sendable (_ time: String, _ runtime: String) -> String = {
        "Cancelled at \($0) (runtime: \($1) seconds)"
    }

    public var stoppedFailedConditions: @Sendable (_ time: String, _ runtime: String) -> String = {
        "Stopped because a condition failed at \($0) (runtime: \($1) seconds)"
    }

    public var stoppedFailedSingle: @Sendable (_ time: String, _ runtime: String) -> String = {
        "Stopped because only a single execution is allowed at \($0) (runtime: \($1) seconds)"
    }

    public var stoppedFailedMaxRuns: @Sendable (_ time: String, _ runtime: String) -> String = {
        "Stopped because maximum number of parallel runs reached at \($0) (runtime: \($1) seconds)"
    }

    public var stoppedError: @Sendable (_ time: String, _ runtime: String) -> String = {
        "Stopped because an error was encountered at \($0) (runtime: \($1) seconds)"
    }

    public var stoppedUnknownReason: @Sendable (_ reason: String, _ time: String, _ runtime: String) -> String = {
        "Stopped because of unknown reason \($0) at \($1) (runtime: \($2) seconds)"
    }

    public var evaluatedNotTriggered: @Sendable (_ time: String) -> String = { "Evaluated a change at \($0)" }
    public var notTriggered: @Sendable (_ time: String) -> String = {
        "Did not trigger at \($0). Select the trigger step details to see why."
    }

    /// `messages.disabled`.
    public var disabled = "(disabled)"
    /// `messages.show_more_items`.
    public var showMoreItems: @Sendable (_ count: Int) -> String = {
        "Show \($0) more \($0 == 1 ? "item" : "items")"
    }

    /// `messages.triggered_by`: who triggered (the trigger's alias, when it has one), by what (the
    /// server's description of the trigger, `nil` for a run started by hand) and when.
    public var triggeredBy: @Sendable (_ alias: String?, _ trigger: String?, _ time: String) -> String = {
        let who = $0.map { "\($0) triggered" } ?? "Triggered"
        let how = $1.map { "by the \($0)" } ?? "manually"
        return "\(who) \(how) at \($2)"
    }

    public var pathErrorMessage: @Sendable (_ path: String) -> String = {
        "Unable to extract path \($0). Download trace and report as bug."
    }

    public var notAllEntriesRelatedAutomation = "Not all shown activity might be related to this automation."
    public var notAllEntriesRelatedScript = "Not all shown activity might be related to this script."
    /// What the timeline writes between two steps more than a second apart, after how long: the
    /// frontend writes "later" in English whatever the language.
    public var later: @Sendable (_ elapsed: String) -> String = { "\($0) later" }
    /// What the timeline writes of a logbook entry with no message, before its state.
    public var turned: @Sendable (_ state: String) -> String = { "turned \($0)" }
    /// `automation.editor.actions.type.wait_for_trigger.on_complete`.
    public var waitOnComplete = "On complete"
    /// `automation.editor.actions.type.wait_for_trigger.on_timeout`.
    public var waitOnTimeout = "On timeout"

    // MARK: The run picker (`trace.picker.*`)

    public var pickerStillRunning = "Still running"
    public var pickerDebugged = "Debugged"
    public var pickerFinished: @Sendable (_ runtime: String) -> String = { "Finished (runtime: \($0)s)" }
    public var pickerAborted: @Sendable (_ runtime: String) -> String = { "Aborted (runtime: \($0)s)" }
    public var pickerCancelled: @Sendable (_ runtime: String) -> String = { "Cancelled (runtime: \($0)s)" }
    public var pickerStoppedFailedConditions = "Stopped because a condition failed"
    public var pickerStoppedFailedSingle = "Stopped because only a single execution is allowed"
    public var pickerStoppedFailedMaxRuns = "Stopped because maximum number of parallel runs reached"
    public var pickerStoppedError: @Sendable (_ error: String, _ runtime: String) -> String = {
        "Stopped on error: \($0) (runtime: \($1)s)"
    }

    public var pickerStoppedUnknownReason: @Sendable (_ runtime: String) -> String = {
        "Stopped for an unknown reason (runtime: \($0)s)"
    }

    public var pickerNotTriggered = "Did not trigger"

    public init() {}

    /// What the run picker says under a run's start: how it ended (`ha-trace-picker`).
    public func pickerDescription(of run: AutomationTraceSummary) -> String {
        let runtime = run.runtime ?? ""
        switch run.outcome {
        case .stillRunning: return pickerStillRunning
        case .debugged: return pickerDebugged
        case .notTriggered: return pickerNotTriggered
        case .finished: return pickerFinished(runtime)
        case .aborted: return pickerAborted(runtime)
        case .cancelled: return pickerCancelled(runtime)
        case .failedConditions: return pickerStoppedFailedConditions
        case .failedSingle: return pickerStoppedFailedSingle
        case .failedMaxRuns: return pickerStoppedFailedMaxRuns
        case .error: return pickerStoppedError(run.error ?? "", runtime)
        case .unknownReason: return pickerStoppedUnknownReason(runtime)
        }
    }

    /// The timeline's last line: how the run ended, when, and how long it took
    /// (`hat-trace-timeline`).
    public func footer(of run: AutomationTraceSummary, time: String) -> String {
        let runtime = run.runtime ?? ""
        switch run.outcome {
        case .stillRunning: return stillRunning
        case .debugged: return debugged
        case .notTriggered: return notTriggered(time)
        case .finished: return finished(time, runtime)
        case .aborted: return aborted(time, runtime)
        case .cancelled: return cancelled(time, runtime)
        case .failedConditions: return stoppedFailedConditions(time, runtime)
        case .failedSingle: return stoppedFailedSingle(time, runtime)
        case .failedMaxRuns: return stoppedFailedMaxRuns(time, runtime)
        case .error: return stoppedError(time, runtime)
        case .unknownReason: return stoppedUnknownReason(run.executionReason ?? "", time, runtime)
        }
    }

    /// `messages.not_all_entries_are_related_*_note`.
    public func logbookNote(_ domain: AutomationsItemDomain) -> String {
        domain == .script ? notAllEntriesRelatedScript : notAllEntriesRelatedAutomation
    }

    /// `trace.tabs.automation_config`, `script_config`.
    public func tabConfig(_ domain: AutomationsItemDomain) -> String {
        domain == .script ? tabScriptConfig : tabAutomationConfig
    }

    /// `trace.edit_automation`, `script.trace.edit_script`.
    public func edit(_ domain: AutomationsItemDomain) -> String {
        domain == .script ? editScript : editAutomation
    }

    /// `trace.tabs.*`.
    public func tab(_ tab: AutomationTraceTab, domain: AutomationsItemDomain) -> String {
        switch tab {
        case .details: tabDetails
        case .timeline: tabTimeline
        case .logbook: tabLogbook
        case .config: tabConfig(domain)
        case .blueprint: tabBlueprintConfig
        case .unknown: ""
        }
    }

    /// `trace.tabs.*`, for the tabs of a step's details.
    public func tab(_ tab: AutomationTraceStepTab) -> String {
        switch tab {
        case .stepConfig: tabStepConfig
        case .changedVariables: tabChangedVariables
        case .logbook: tabLogbook
        case .unknown: ""
        }
    }
}
