import Foundation

/// What the companion app is handed to add a new Matter device with the system's own sheet
/// (`startExternalCommissioning`'s `matter/commission` on the external bus): not a server command.
/// With a preferred Thread network, its credentials go along, so the system can put a Thread
/// device on it.
public enum MatterExternalCommissioning {
    /// The message's payload; `nil` when there is no preferred Thread dataset, and the message is
    /// sent without one.
    ///
    /// - Parameters:
    ///   - datasets: the answer to `thread/list_datasets`, asked only when Thread is loaded.
    ///   - tlv: the preferred dataset's TLV, from `thread/get_dataset_tlv`.
    public static func payload(datasets: [ThreadDataset], tlv: (ThreadDataset) -> String?) -> HADashboardValue? {
        guard let preferred = datasets.first(where: \.isPreferred), let tlv = tlv(preferred) else {
            return nil
        }
        // Built as a dictionary: a literal of the value's own would leave the nulls out.
        return .object([
            "active_operational_dataset": .string(tlv),
            "border_agent_id": preferred.preferredBorderAgentId.map(HADashboardValue.string) ?? .null,
            "mac_extended_address": preferred.preferredExtendedAddress.map(HADashboardValue.string) ?? .null,
            "extended_pan_id": .string(preferred.extendedPanId),
        ])
    }

    /// The identifiers that say a device of the registry is a Matter node (`deviceid_…` under the
    /// `matter` domain), which a newly added node is told by (`watchForNewMatterDevice`).
    public static func nodeIdentifiers(ofDevice value: HADashboardValue) -> [String] {
        (value["identifiers"]?.arrayValue ?? []).compactMap { pair in
            guard let parts = pair.arrayValue, parts.count == 2, parts[0].stringValue == "matter",
                  let id = parts[1].stringValue, id.hasPrefix("deviceid_") else {
                return nil
            }
            return id
        }
    }

    /// The device of a `config/device_registry/list` answer that has a Matter node none of the
    /// devices had before, with whether the device itself was already there (a node added again
    /// joins the device that shares its serial number).
    public static func newDevice(
        in devices: [HADashboardValue],
        knownNodes: Set<String>,
        knownDevices: Set<String>
    ) -> (id: String, existed: Bool)? {
        for device in devices where nodeIdentifiers(ofDevice: device).contains(where: { !knownNodes.contains($0) }) {
            if let id = device["id"]?.stringValue {
                return (id, knownDevices.contains(id))
            }
        }
        return nil
    }
}
