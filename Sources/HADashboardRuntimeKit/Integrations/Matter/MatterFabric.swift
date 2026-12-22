import Foundation

/// A controller a Matter device is added to (`MatterFabricData`).
public struct MatterFabric: Equatable, Identifiable, Sendable {
    public var fabricId: Double
    public var vendorId: Int
    public var fabricIndex: Int
    public var fabricLabel: String?
    public var vendorName: String?

    public var id: Int {
        fabricIndex
    }

    public init(
        fabricId: Double,
        vendorId: Int,
        fabricIndex: Int,
        fabricLabel: String? = nil,
        vendorName: String? = nil
    ) {
        self.fabricId = fabricId
        self.vendorId = vendorId
        self.fabricIndex = fabricIndex
        self.fabricLabel = fabricLabel
        self.vendorName = vendorName
    }

    public init?(value: HADashboardValue) {
        guard let fabricIndex = value["fabric_index"]?.intValue else {
            return nil
        }
        self.init(
            fabricId: value["fabric_id"]?.doubleValue ?? 0,
            vendorId: value["vendor_id"]?.intValue ?? 0,
            fabricIndex: fabricIndex,
            fabricLabel: value["fabric_label"]?.stringValue,
            vendorName: value["vendor_name"]?.stringValue
        )
    }

    /// What the fabric is called: its vendor's name, else its label, else its vendor's id
    /// (`vendor_name || fabric_label || vendor_id`).
    public var name: String {
        if let vendorName, !vendorName.isEmpty {
            return vendorName
        }
        if let fabricLabel, !fabricLabel.isEmpty {
            return fabricLabel
        }
        return String(vendorId)
    }
}
