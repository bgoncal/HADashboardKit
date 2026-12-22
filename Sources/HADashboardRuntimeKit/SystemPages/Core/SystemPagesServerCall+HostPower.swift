import Foundation

extension SystemPagesServerCall {
    /// Rebooting or shutting down the host through the Supervisor, as `rebootHost` and
    /// `shutdownHost` of `data/hassio/host.ts` send it: a `post` that is not timed out
    /// (`timeout: null`), since the host goes away before it answers.
    static func hostPower(_ endpoint: String) -> SystemPagesServerCall {
        SystemPagesServerCall(
            transport: .webSocket(type: supervisorType),
            // Written as a dictionary: a literal of the value's own would drop the null.
            fields: .object(["endpoint": .string(endpoint), "method": "post", "timeout": .null]),
            changesServer: true,
            isDestructive: true
        )
    }
}
