import HADashboardKit

/// What a visual editor calls its fields: the words the frontend has for the form, those every card
/// shares, and the field's own name when nobody has any.
public struct DashboardConfigFormWords: Sendable {
    private let base: String
    private let words: DashboardFrontendWords

    /// Whether the form keeps the words of a field directly under its own name, as those of a section,
    /// a view and a strategy do: `edit_view.subview`, `edit_view.subview_helper`.
    private var isPlain: Bool {
        base.hasPrefix("edit_") || base.hasPrefix("strategy.")
    }

    public init(form: DashboardConfigForm, words: DashboardFrontendWords) {
        self.base = form.wordBase
        self.words = words
    }

    public func label(_ field: HADashboardFormField) -> String {
        found(label: field) ?? DashboardFrontendWords.readable(field.name)
    }

    /// The label the frontend has, `nil` when it has none.
    func found(label field: HADashboardFormField) -> String? {
        if let key = field.raw["label_key"]?.stringValue {
            return words.text(key)
        }
        if isPlain, let label = words.optional("\(base).\(field.name)") {
            return label
        }
        if case .expandable = field.kind {
            return words.optional("\(base).sections.\(field.name).name")
                ?? words.optional("\(base).data.\(field.name)")
                ?? words.optional("card.generic.\(field.name)")
        }
        return words.optional("\(base).data.\(field.name)")
            ?? words.optional("card.generic.\(field.name)")
            // `card.entity-row.secondary` is the one word kept beside the form's own.
            ?? words.optional("\(base).\(field.name)")
    }

    public func helper(_ field: HADashboardFormField) -> String? {
        if let key = field.raw["helper_key"]?.stringValue {
            return words.text(key)
        }
        if isPlain {
            return words.optional("\(base).\(field.name)_helper")
        }
        if case .expandable = field.kind {
            return words.optional("\(base).sections.\(field.name).description")
        }
        if let helper = words.optional("\(base).data_description.\(field.name)") {
            return helper
        }
        guard case .selector(.uiAction) = field.kind else {
            return nil
        }
        return words.optional("action-editor.descriptions.\(field.name)")
    }

    /// The words of a selector's options: `<translation key>.options.<value>`.
    public func localize(_ key: String) -> String? {
        if let own = words.optional("\(base).selector.\(key)") {
            return own
        }
        if isPlain, let own = plainOption(key) {
            return own
        }
        // What several cards ask for is kept once: `camera_view_options.auto`.
        let parts = key.components(separatedBy: ".options.")
        guard parts.count == 2 else {
            return nil
        }
        return words.optional("card.generic.\(parts[0])_options.\(parts[1])")
    }

    /// The frontend writes the options of these forms in three ways: `layout_options.center`,
    /// `background.size.options.cover` and `types.panel`.
    private func plainOption(_ key: String) -> String? {
        let descriptions = key.components(separatedBy: ".options_description.")
        if descriptions.count == 2 {
            return words.optional("\(base).\(descriptions[0])_options.\(descriptions[1])_description")
        }
        let parts = key.components(separatedBy: ".options.")
        guard parts.count == 2 else {
            return nil
        }
        return words.optional("\(base).\(parts[0])_options.\(parts[1])")
            ?? words.optional("\(base).\(key)")
            ?? words.optional("\(base).\(parts[0]).\(parts[1])")
    }
}
