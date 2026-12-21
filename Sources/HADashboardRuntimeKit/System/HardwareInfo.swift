import Foundation

/// What the hardware page shows: the board the server runs on, the radios and sticks plugged into
/// it (`hardware/info`, or the Supervisor's board), and the devices the Supervisor sees.
public struct HardwareInfo: Equatable, Sendable {
    /// The board's name, or `nil` for hardware nobody names.
    public var boardName: String?
    /// The Supervisor's id for the board (`green`, `rpi4-64`).
    public var boardId: String?
    public var documentationURL: URL?
    public var dongles: [HardwareDongle]
    /// The devices the Supervisor sees attached (`/hardware/info`).
    public var devices: [HardwareDevice]

    public init(
        boardName: String? = nil,
        boardId: String? = nil,
        documentationURL: URL? = nil,
        dongles: [HardwareDongle] = [],
        devices: [HardwareDevice] = []
    ) {
        self.boardName = boardName
        self.boardId = boardId
        self.documentationURL = documentationURL
        self.dongles = dongles
        self.devices = devices
    }

    /// The hardware a `hardware/info` answer names, the Supervisor's board and the devices it sees
    /// (`ha-config-hardware-overview`): the board an integration names first, the Supervisor's next.
    public init(hardware: HADashboardValue?, operatingSystem: HADashboardValue?, supervisorDevices: HADashboardValue?) {
        let entries = hardware?["hardware"]?.arrayValue ?? []
        let board = entries.first { $0["board"] != nil }
        var boardName = board?["name"]?.stringValue
        var boardId = board?["board"]?["hassio_board_id"]?.stringValue
        if board == nil, let osBoard = operatingSystem?["board"]?.stringValue {
            boardId = osBoard
            boardName = HardwareBoard.name(of: osBoard)
        }
        self.init(
            boardName: boardName,
            boardId: boardId,
            documentationURL: board?["url"]?.stringValue.flatMap(URL.init(string:)).flatMap { url in
                ["http", "https"].contains(url.scheme?.lowercased() ?? "") ? url : nil
            },
            dongles: entries.compactMap { entry in
                guard entry["dongle"] != nil else {
                    return nil
                }
                return HardwareDongle(
                    name: entry["name"]?.stringValue ?? "",
                    manufacturer: entry["dongle"]?["manufacturer"]?.stringValue,
                    description: entry["dongle"]?["description"]?.stringValue
                )
            },
            devices: (supervisorDevices?["devices"]?.arrayValue ?? []).compactMap(HardwareDevice.init(value:))
        )
    }
}
