import Combine
import HADashboardKit

/// One configuration being edited, as its form or as YAML (`hui-element-editor`): a card in its
/// dialog, a card inside a stack, a row, a feature, a heading's badge.
///
/// It holds no configuration of its own: what is edited belongs to whoever shows the editor, and is
/// passed in each time. What is written goes back whole, with everything no field shows.
@MainActor
public final class DashboardConfigEditorModel: ObservableObject {
    public let kind: DashboardConfigFormKind
    /// What the editor around it knows: the entity of the tile a feature belongs to.
    public let surroundings: [String: HADashboardValue]
    /// Whether the user, or a configuration no form can show, chose YAML.
    @Published public private(set) var isYAML = false
    /// What is written in the YAML editor.
    @Published public private(set) var yaml = ""
    /// Why what is written in the YAML editor cannot be used, `nil` when it can.
    @Published public private(set) var yamlProblem: DashboardEditorYAMLProblem?
    /// What the recorder keeps of the statistics the configuration names.
    @Published private var statistics: [String: DashboardStatisticMetadata] = [:]

    private let context: DashboardContext
    /// The configuration the YAML text says, so that a change made elsewhere is told from the text's own.
    private var yamlValue: HADashboardValue?
    private var cached: (value: HADashboardValue, form: Result<DashboardConfigForm, DashboardConfigFormProblem>)?

    public init(
        kind: DashboardConfigFormKind,
        value: HADashboardValue,
        context: DashboardContext,
        surroundings: [String: HADashboardValue] = [:]
    ) {
        self.kind = kind
        self.context = context
        self.surroundings = surroundings
        showYAMLWhenNeeded(value)
    }

    // MARK: The form

    /// The form of a configuration, or why it has none.
    public func form(for value: HADashboardValue) -> Result<DashboardConfigForm, DashboardConfigFormProblem> {
        if let cached, cached.value == value {
            return cached.form
        }
        guard let config = config(of: value) else {
            return .failure(DashboardConfigFormProblem(.missingType))
        }
        let form = DashboardConfigForms.make(kind, DashboardConfigFormSource(
            config: config,
            context: context,
            surroundings: surroundings,
            statistics: statistics
        ))
        cached = (value, form)
        return form
    }

    /// The configuration once the form's fields say something else; as it was when it has no form.
    public func applying(_ data: [String: HADashboardValue], to value: HADashboardValue) -> HADashboardValue {
        guard let config = config(of: value), let form = try? form(for: value).get() else {
            return value
        }
        let written = form.applying(data)
        if written == config {
            return value
        }
        // An item that was nothing but an entity stays that while nothing else is said of it.
        if value.objectValue == nil, written.count == 1, let entity = written[kind.bareKey]?.stringValue {
            return .string(entity)
        }
        return .object(written)
    }

    private func config(of value: HADashboardValue) -> [String: HADashboardValue]? {
        if let object = value.objectValue {
            return object
        }
        guard kind.allowsBareEntity, let entity = value.stringValue else {
            return nil
        }
        return [kind.bareKey: .string(entity)]
    }

    // MARK: YAML

    /// Whether the user can choose between the two: a configuration no form can show has only YAML.
    public func canToggle(_ value: HADashboardValue) -> Bool {
        guard isYAML else {
            return true
        }
        return yamlProblem == nil && (try? form(for: value).get()) != nil
    }

    public func toggle(_ value: HADashboardValue) {
        guard canToggle(value) else {
            return
        }
        if isYAML {
            isYAML = false
        } else {
            showYAML(value)
        }
    }

    /// Takes what was written in the YAML editor.
    ///
    /// - Returns: the configuration it says, `nil` while it says none.
    public func edit(yaml text: String) -> HADashboardValue? {
        yaml = text
        switch Self.value(ofYAML: text, kind: kind) {
        case let .success(value):
            yamlProblem = nil
            yamlValue = value
            return value
        case let .failure(problem):
            yamlProblem = problem
            return nil
        }
    }

    /// The configuration is another one than before: what was typed in one of the editors, or what
    /// was pasted over it. Goes to YAML when no form can show it, and rewrites the text only when it
    /// says something else, so that what is being typed keeps its spelling.
    public func valueChanged(_ value: HADashboardValue) {
        if isYAML {
            if yamlValue != value {
                showYAML(value)
            }
        } else {
            showYAMLWhenNeeded(value)
        }
    }

    private func showYAMLWhenNeeded(_ value: HADashboardValue) {
        if case .failure = form(for: value) {
            showYAML(value)
        }
    }

    private func showYAML(_ value: HADashboardValue) {
        yaml = value == .object([:]) || value.isNull ? "" : AutomationYAML.string(from: value)
        yamlValue = value
        yamlProblem = nil
        if case let .failure(problem) = Self.value(ofYAML: yaml, kind: kind), !yaml.isEmpty {
            yamlProblem = problem
        }
        isYAML = true
    }

    static func value(
        ofYAML text: String,
        kind: DashboardConfigFormKind
    ) -> Result<HADashboardValue, DashboardEditorYAMLProblem> {
        guard let value = try? HADashboardValue(preservingYAML: text) else {
            return .failure(.invalid)
        }
        if kind.allowsBareEntity, value.stringValue?.isEmpty == false {
            return .success(value)
        }
        guard value.objectValue != nil else {
            return .failure(.invalid)
        }
        if value["type"]?.stringValue?.isEmpty ?? kind.requiresType {
            return .failure(.missingType)
        }
        // A section whose strategy says nothing cannot be written (`hui-dialog-edit-section`).
        if kind == .section, let strategy = value.objectValue?["strategy"],
           strategy["type"]?.stringValue?.isEmpty ?? true {
            return .failure(.missingType)
        }
        return .success(value)
    }

    // MARK: Statistics

    /// The statistics the configuration names, whose metadata say which of their values there are.
    public func statisticIds(of value: HADashboardValue) -> [String] {
        let type = DashboardCardType(type: value["type"]?.stringValue)
        guard kind == .card, [.statistic, .statisticsGraph].contains(type) else {
            return []
        }
        let entities = value["entities"]?.arrayValue ?? []
        let ids = entities.compactMap(DashboardConfigFormSource.entityId(of:))
            + [value["entity"]?.stringValue].compactMap { $0 }
        return ids.filter { !$0.isEmpty }
    }

    public func loadStatistics(_ ids: [String]) async {
        let missing = ids.filter { statistics[$0] == nil }
        guard !missing.isEmpty else {
            return
        }
        let loaded = await context.loadStatisticsMetadata(missing)
        guard !loaded.isEmpty else {
            return
        }
        cached = nil
        statistics.merge(loaded) { _, new in new }
    }
}
