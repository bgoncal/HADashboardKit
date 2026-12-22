import Foundation

/// An address of the energy configuration (`ha-config-energy`): a tab, or under it the editor of
/// one of its sources, devices or fixed costs, which is at `<tab>/<kind>/<key>` with `new` as the
/// key of what is being added.
public struct EnergyConfigRoute: Hashable, Sendable {
    public var tab: EnergyConfigTab
    public var editor: Editor?

    /// What an editor page edits: its kind, and the key the item is found by (a source's statistic
    /// id, a cost's name), unescaped.
    public struct Editor: Hashable, Sendable {
        public var kind: EnergyConfigEditorKind
        public var key: String

        public init(kind: EnergyConfigEditorKind, key: String) {
            self.kind = kind
            self.key = key
        }

        /// Whether the page adds an item rather than changing one.
        public var isNew: Bool {
            key == EnergyConfigRoute.newKey
        }
    }

    public init(tab: EnergyConfigTab, editor: Editor? = nil) {
        self.tab = tab
        self.editor = editor
    }

    /// Where the configuration is served.
    public static let prefix = "/config/energy"
    /// The key of an item that does not exist yet.
    public static let newKey = "new"

    /// Reads an address the way the page does (`willUpdate`): no tab or one it does not know is
    /// the electricity, and an editor without a key or of a kind the tab does not have is the tab
    /// itself. `nil` when the address is not under `/config/energy`.
    public init?(address: String) {
        let end = address.firstIndex { $0 == "?" || $0 == "#" } ?? address.endIndex
        let path = String(address[..<end])
        guard path == Self.prefix || path.hasPrefix(Self.prefix + "/") else {
            return nil
        }
        // `route.path.split("/")`, without its empty first part.
        let parts = path.dropFirst(Self.prefix.count).split(separator: "/", omittingEmptySubsequences: false)
            .dropFirst().map(String.init)
        guard let first = parts.first, let tab = EnergyConfigTab(rawValue: first), tab != .unknown else {
            self.init(tab: .electricity)
            return
        }
        let key = parts.dropFirst(2).joined(separator: "/")
        guard parts.count > 1, !parts[1].isEmpty, !key.isEmpty,
              let kind = EnergyConfigEditorKind(rawValue: parts[1]), tab.editorKinds.contains(kind) else {
            self.init(tab: tab)
            return
        }
        self.init(tab: tab, editor: Editor(kind: kind, key: key.removingPercentEncoding ?? key))
    }

    /// The address on the server, an editor's key escaped as the frontend's `encodeURIComponent`
    /// escapes it.
    public var address: String {
        var address = Self.prefix + "/" + (tab == .unknown ? EnergyConfigTab.electricity : tab).rawValue
        if let editor {
            address += "/" + editor.kind.rawValue + "/" + Self.escape(editor.key)
        }
        return address
    }

    /// The path the frontend ends on for one under `/config/energy`; any other is handed back.
    static func canonicalAddress(ofPath path: String) -> String {
        guard let route = EnergyConfigRoute(address: path) else {
            return path
        }
        // An editor's address is left as it was written: only what is redirected changes.
        return route.editor == nil ? route.address : path
    }

    /// `encodeURIComponent`: letters, digits and `-_.!~*'()` as they are.
    private static func escape(_ key: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-_.!~*'()")
        // Only ASCII letters and digits stay as they are.
        allowed.formIntersection(CharacterSet(charactersIn: "\u{0}" ... "\u{7F}"))
        return key.addingPercentEncoding(withAllowedCharacters: allowed) ?? key
    }
}
