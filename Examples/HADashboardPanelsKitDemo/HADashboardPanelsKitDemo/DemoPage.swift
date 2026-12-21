import SFSafeSymbols

/// The pages the demo opens, in the order the root list shows them.
enum DemoPage: String, CaseIterable, Identifiable {
    case calendar
    case todo
    case energy
    case history
    case logbook
    case map
    case updates
    case repairs
    case discoveredDevices = "discovered_devices"
    case media
    case profile
    case areas
    case devices
    case entities
    case integrations
    case automations
    case scenes
    case scripts
    case helpers
    case labels
    case tags
    case people
    case zones
    case users
    case system
    case voiceAssistants = "voice_assistants"
    case dashboards
    case energyConfiguration = "energy_configuration"
    case tools

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .calendar: "Calendar"
        case .todo: "To-do lists"
        case .energy: "Energy"
        case .history: "History"
        case .logbook: "Activity"
        case .map: "Map"
        case .updates: "Updates"
        case .repairs: "Repairs"
        case .discoveredDevices: "Discovered devices"
        case .media: "Media"
        case .profile: "Profile"
        case .areas: "Areas"
        case .devices: "Devices"
        case .entities: "Entities"
        case .integrations: "Integrations"
        case .automations: "Automations"
        case .scenes: "Scenes"
        case .scripts: "Scripts"
        case .helpers: "Helpers"
        case .labels: "Labels"
        case .tags: "Tags"
        case .people: "People"
        case .zones: "Zones"
        case .users: "Users"
        case .system: "System"
        case .voiceAssistants: "Voice assistants"
        case .dashboards: "Dashboards"
        case .energyConfiguration: "Energy configuration"
        case .tools: "Developer tools"
        }
    }

    var symbol: SFSymbol {
        switch self {
        case .calendar: .calendar
        case .todo: .checklist
        case .energy: .boltFill
        case .history: .chartXyaxisLine
        case .logbook: .listBullet
        case .map: .map
        case .updates: .arrowTriangle2Circlepath
        case .repairs: .wrenchAndScrewdriver
        case .discoveredDevices: .antennaRadiowavesLeftAndRight
        case .media: .playRectangle
        case .profile: .personCropCircle
        case .areas: .sofa
        case .devices: .lightbulb2
        case .entities: .squareStack3dUp
        case .integrations: .puzzlepiece
        case .automations: .gearshape2
        case .scenes: .paintpalette
        case .scripts: .scroll
        case .helpers: .wrench
        case .labels: .tag
        case .tags: .wave3Right
        case .people: .person2
        case .zones: .mappin
        case .users: .personBadgeKey
        case .system: .gearshape
        case .voiceAssistants: .mic
        case .dashboards: .squareGrid2x2
        case .energyConfiguration: .boltCircle
        case .tools: .hammer
        }
    }

    /// Whether the page brings its own navigation stack, as the app's tabs do, rather than being
    /// pushed onto one, as the settings pages are.
    var hasOwnNavigation: Bool {
        switch self {
        case .calendar, .todo, .energy, .history, .logbook, .map, .media, .profile: true
        case .updates, .repairs, .discoveredDevices: false
        case .areas, .devices, .entities, .integrations, .automations, .scenes, .scripts, .helpers, .labels, .tags,
             .people, .zones, .users: false
        }
    }

    /// Whether the page is one about the home's registries, drawn on their fixtures.
    var isRegistryPage: Bool {
        switch self {
        case .areas, .devices, .entities, .integrations, .automations, .scenes, .scripts, .helpers, .labels, .tags,
             .people, .zones, .users: true
        default: false
        case .updates, .repairs, .discoveredDevices, .system, .voiceAssistants, .dashboards, .energyConfiguration,
             .tools: false
        }
    }
}
