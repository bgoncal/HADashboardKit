import Foundation

extension SystemPagesServerCall {
    /// How long the server waits for the Supervisor's answer, as the frontend's `timeout` says.
    enum SupervisorTimeout: Equatable {
        /// The field is left out: the server's own ten seconds.
        case standard
        /// `timeout: null`: for as long as it takes.
        case none
        /// `timeout: <seconds>`.
        case seconds(Int)
    }

    /// A call of the Supervisor's API as the machine's pages make them, most of which wait
    /// without a time limit (`timeout: null`) and some of which carry query parameters (`params`).
    static func machineSupervisor(
        _ endpoint: String,
        method: String = "get",
        data: HADashboardValue? = nil,
        params: HADashboardValue? = nil,
        timeout: SupervisorTimeout = .none,
        isDestructive: Bool = false
    ) -> SystemPagesServerCall {
        var call = supervisor(endpoint, method: method, data: data, isDestructive: isDestructive)
        var fields = call.fields.objectValue ?? [:]
        switch timeout {
        case .standard: break
        case .none: fields["timeout"] = .null
        case let .seconds(seconds): fields["timeout"] = .number(Double(seconds))
        }
        if let params {
            fields["params"] = params
        }
        call.fields = .object(fields)
        return call
    }
}
