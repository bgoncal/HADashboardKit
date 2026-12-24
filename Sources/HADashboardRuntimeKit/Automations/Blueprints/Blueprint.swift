import Foundation

/// A blueprint as `blueprint/list` answers it (`BlueprintOrError`): what it is called, where it
/// comes from and the inputs it asks for, or why the server could not read it.
///
/// The server writes a blueprint's inputs as a mapping, in the order the blueprint's author gave
/// them. ``HADashboardValue`` does not keep the order of a mapping's keys, so the inputs, and a
/// section's, are listed in the order of their keys, not the author's.
public struct Blueprint: Identifiable, Equatable, Sendable {
    /// The file the blueprint is in, under its domain's blueprints folder:
    /// `homeassistant/motion_light.yaml`.
    public let path: String
    public let domain: AutomationsItemDomain
    /// The blueprint's name; its path for one the server could not read.
    public let name: String
    public let description: String?
    public let author: String?
    /// Where the blueprint was imported from.
    public let sourceURL: String?
    /// `homeassistant.min_version`: the oldest server the blueprint works on.
    public let minimumVersion: String?
    /// Why the server could not read the blueprint, for one it lists as `{"error": …}`.
    public let error: String?
    public let entries: [BlueprintInputEntry]

    /// `automation/homeassistant/motion_light.yaml`: what tells a blueprint from the same path of
    /// the other domain, the frontend's `fullpath`.
    public var id: String {
        "\(domain.rawValue)/\(path)"
    }

    public init(
        path: String,
        domain: AutomationsItemDomain,
        name: String,
        description: String? = nil,
        author: String? = nil,
        sourceURL: String? = nil,
        minimumVersion: String? = nil,
        error: String? = nil,
        entries: [BlueprintInputEntry] = []
    ) {
        self.path = path
        self.domain = domain
        self.name = name
        self.description = description
        self.author = author
        self.sourceURL = sourceURL
        self.minimumVersion = minimumVersion
        self.error = error
        self.entries = entries
    }

    /// Reads one entry of `blueprint/list`: `{"metadata": …}`, or `{"error": …}`.
    ///
    /// - Parameter domain: the domain the list was asked for, which an errored entry does not say.
    public init(path: String, value: HADashboardValue, domain: AutomationsItemDomain) {
        if let error = value["error"]?.stringValue {
            self.init(path: path, domain: domain, name: path, error: error)
            return
        }
        let metadata = value["metadata"] ?? .object([:])
        self.init(
            path: path,
            domain: metadata["domain"]?.stringValue.map(AutomationsItemDomain.init) ?? domain,
            name: metadata["name"]?.stringValue ?? path,
            description: metadata["description"]?.stringValue,
            author: metadata["author"]?.stringValue,
            sourceURL: metadata["source_url"]?.stringValue,
            minimumVersion: metadata["homeassistant"]?["min_version"]?.stringValue,
            entries: Self.sortedEntries(metadata.objectValue?["input"]).map { key, value in
                value.objectValue?["input"] != nil
                    ? .section(BlueprintInputSection(key: key, value: value))
                    : .input(BlueprintInput(key: key, value: value))
            }
        )
    }

    /// The blueprints of a `blueprint/list` answer, by name.
    public static func list(from value: HADashboardValue, domain: AutomationsItemDomain) -> [Blueprint] {
        (value.objectValue ?? [:])
            .map { Blueprint(path: $0.key, value: $0.value, domain: domain) }
            .sorted {
                let order = $0.name.localizedStandardCompare($1.name)
                return order == .orderedSame ? $0.path < $1.path : order == .orderedAscending
            }
    }

    /// A mapping's entries in the order of their keys, `null` values among them.
    static func sortedEntries(_ value: HADashboardValue?) -> [(String, HADashboardValue)] {
        (value?.objectValue ?? [:]).sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
    }

    public var sourceType: BlueprintSourceType {
        BlueprintSourceType(sourceURL: sourceURL)
    }

    /// Whether every word of a search is in what the blueprint is called, what it says of itself or
    /// its author, as the frontend's dialog searches them; every blueprint for an empty search.
    public func matches(_ query: String) -> Bool {
        query.split(whereSeparator: \.isWhitespace).allSatisfy { word in
            [name, description, author].contains { $0?.localizedStandardContains(word) == true }
        }
    }

    /// Every input the blueprint asks for, those of its sections among them.
    public var inputs: [BlueprintInput] {
        entries.flatMap(\.inputs)
    }

    public func input(_ key: String) -> BlueprintInput? {
        inputs.first { $0.key == key }
    }

    public func section(_ key: String) -> BlueprintInputSection? {
        entries.lazy.compactMap { entry -> BlueprintInputSection? in
            if case let .section(section) = entry, section.key == key {
                return section
            }
            return nil
        }.first
    }

    /// The form that asks for the blueprint's inputs, as `blueprint-generic-editor.ts` draws it:
    /// each input by its selector, required when it has no default; a section as a part that folds
    /// away, open unless it says collapsed and none of its inputs has to be filled in, its inputs'
    /// values kept flat with the others'.
    public var formFields: [HADashboardFormField] {
        entries.map { entry in
            switch entry {
            case let .input(input):
                input.formField()
            case let .section(section):
                HADashboardFormField(
                    name: section.key,
                    kind: .expandable(
                        fields: section.inputs.map { $0.formField(sectionVisible: section.visible) },
                        title: section.title,
                        icon: section.icon,
                        isExpanded: !section.isCollapsed || section.hasRequiredInput,
                        flatten: true
                    ),
                    visible: section.visible
                )
            }
        }
    }

    /// The value of every input: what was given, else its default. What the inputs' selectors and
    /// `visible` conditions read, as the frontend's `_inputValues`.
    public func values(for input: [String: HADashboardValue]) -> [String: HADashboardValue] {
        var values: [String: HADashboardValue] = [:]
        for item in inputs {
            values[item.key] = input[item.key] ?? item.defaultValue
        }
        return values
    }

    /// What `use_blueprint.input` becomes once the form shows `shown`: the inputs given so far,
    /// with those whose value was changed from what the form showed for them (their default, when
    /// none was given). An input left at its default is not written, as the frontend leaves it.
    public func input(
        _ input: [String: HADashboardValue],
        changedTo shown: [String: HADashboardValue]
    ) -> [String: HADashboardValue] {
        let before = values(for: input)
        var input = input
        for item in inputs where shown[item.key] != before[item.key] {
            // An emptied field is written as the empty text, as the frontend's selectors do.
            input[item.key] = shown[item.key] ?? ""
        }
        return input
    }

    /// The keys of the inputs that have to be filled in and are not: those with no default and no
    /// value, or an empty one, among the inputs that show.
    public func missingInputs(in input: [String: HADashboardValue]) -> [String] {
        HADashboardFormField.missingRequired(formFields, in: values(for: input))
    }
}
