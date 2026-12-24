import Foundation

extension SystemPagesServerCall {
    /// `getConfigEntries` with a `domain`: the entries of one integration.
    static func configEntries(domain: String) -> SystemPagesServerCall {
        read("config_entries/get", ["domain": .string(domain)])
    }

    /// `enableConfigEntry`: nobody disables the entry any more, which has to be said with a null.
    static func enableConfigEntry(_ entryId: String) -> SystemPagesServerCall {
        write("config_entries/disable", .object(["entry_id": .string(entryId), "disabled_by": .null]))
    }

    /// `deleteConfigEntry`.
    static func deleteConfigEntry(_ entryId: String) -> SystemPagesServerCall {
        SystemPagesServerCall(
            transport: .rest(method: .delete, path: "/api/config/config_entries/entry/\(entryId)"),
            changesServer: true,
            isDestructive: true
        )
    }
}
