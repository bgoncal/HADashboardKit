import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What "Add integration" lists, finds and opens, by the rules of the frontend's dialog.
struct IntegrationDescriptionsTests {
    private static let answer: HADashboardValue = [
        "core": [
            "integration": [
                "hue": ["name": "Philips Hue", "config_flow": true, "integration_type": "hub"],
                "apple": ["name": "Apple", "integrations": [
                    "apple_tv": ["name": "Apple TV", "config_flow": true, "integration_type": "device"],
                    "homekit_controller": ["name": "HomeKit Device", "config_flow": true, "integration_type": "hub"],
                    "itunes": ["name": "Apple iTunes", "integration_type": "hub"],
                    "apple_usb": ["name": "Apple USB", "config_flow": true, "integration_type": "hardware"],
                ]],
                "ikea": ["name": "IKEA", "iot_standards": ["zigbee", "matter", "thread"]],
                "nothing": ["name": "Nothing to add", "iot_standards": ["thread"]],
                "matter": ["name": "Matter", "config_flow": true, "integration_type": "hub"],
                "yellow": ["name": "Yellow", "config_flow": true, "integration_type": "hardware"],
                "command_line": ["name": "Command Line", "integration_type": "hub"],
                "roborock": [
                    "name": "Roborock", "config_flow": true, "integration_type": "hub", "iot_class": "cloud_polling",
                ],
                "raven": ["name": "Raven", "supported_by": "roborock", "integration_type": "virtual"],
                "lost": ["name": "Lost", "supported_by": "gone", "integration_type": "virtual"],
            ],
            "helper": [
                "template": ["name": "Template", "config_flow": true, "integration_type": "helper"],
            ],
        ],
        "custom": [
            "integration": [
                "hue": [
                    "name": "Hue, my own", "config_flow": true, "integration_type": "hub", "overwrites_built_in": true,
                ],
                "itunes": ["name": "iTunes, my own", "config_flow": true, "integration_type": "hub"],
            ],
        ],
    ]

    private let descriptions = IntegrationDescriptions(Self.answer)

    private func integration(_ domain: String) throws -> IntegrationDescription {
        try #require(descriptions.integration(domain))
    }

    @Test func theListLeavesOutHardwareAndWhatIsSetUpInYAML() {
        #expect(descriptions.offered.map(\.domain) == [
            "apple", "hue", "ikea", "itunes", "matter", "raven", "roborock",
        ])
    }

    @Test func aCustomIntegrationTakesThePlaceOfTheOneItReplaces() throws {
        #expect(try integration("hue").name == "Hue, my own")
        #expect(try integration("hue").isCustom)
        let child = try #require(try integration("apple").integrations.first { $0.domain == "itunes" })
        #expect(child.name == "iTunes, my own")
        #expect(try integration("hue").replacesBuiltIn)
        #expect(!child.replacesBuiltIn)
    }

    @Test func whatNeedsTheInternetSaysSo() throws {
        #expect(try integration("roborock").isCloud)
        #expect(try !integration("matter").isCloud)
    }

    @Test func anIntegrationInsideABrandIsFound() throws {
        #expect(try integration("apple_tv").name == "Apple TV")
        #expect(descriptions.integration("gone") == nil)
    }

    @Test func aSearchFindsBrandsIntegrationsAndHelpers() {
        let apple = descriptions.search(" apple ")
        #expect(apple.brands.map(\.domain) == ["apple"])
        #expect(apple.integrations.map(\.domain) == ["apple_tv"])
        #expect(apple.helpers.isEmpty)
        // Set up in YAML, so only a search shows it.
        #expect(descriptions.search("command").integrations.map(\.domain) == ["command_line"])
        #expect(descriptions.search("templ").helpers.map(\.domain) == ["template"])
        // Its supporter is unknown to the server.
        #expect(descriptions.search("lost").isEmpty)
        #expect(descriptions.search("yellow").isEmpty)
    }

    @Test func whatStartsWithTheQueryComesFirst() {
        // "Hue, my own" and "iTunes, my own" contain it, "Matter" only starts with the first letter.
        #expect(descriptions.search("m").integrations.first?.domain == "matter")
    }

    @Test func aBrandsPageStartsWithItsStandardsAndEndsWithItsYAMLOnes() throws {
        #expect(try integration("ikea").pageRows == [.addDevice(.zha), .addDevice(.matter)])
        #expect(try integration("apple").pageRows.map(\.id) == [
            "integration-apple_tv", "integration-homekit_controller", "integration-itunes",
        ])
        #expect(try integration("nothing").pageRows.isEmpty)
    }

    @Test func aProtocolsPageAddsADeviceBeforeAnotherSetUp() throws {
        let matter = try integration("matter")
        #expect(matter.pageRows == [.addDevice(.matter), .setUp(matter)])
        #expect(matter.pageRows.map(\.id) == ["device-matter", "set-up-matter"])
        #expect(!matter.isBrand)
    }

    @Test func discoveredDevicesAreTheBrandsIntegrations() throws {
        #expect(try integration("apple").flowDomains == ["apple_tv", "itunes", "apple_usb"])
        #expect(try integration("hue").flowDomains == ["hue"])
    }

    @Test func pickingFollowsTheFrontendsOrder() throws {
        let nothing = IntegrationPickContext()
        #expect(try IntegrationPick(integration("raven"), in: nothing) == .supportedBy("roborock"))
        #expect(try IntegrationPick(integration("apple"), in: nothing) == .page)
        #expect(try IntegrationPick(integration("ikea"), in: nothing) == .page)
        #expect(try IntegrationPick(integration("hue"), in: nothing) == .flow)
        #expect(try IntegrationPick(integration("command_line"), in: nothing) == .yaml)
        let discovered = IntegrationPickContext(discoveredDomains: ["hue"])
        #expect(try IntegrationPick(integration("hue"), in: discovered) == .page)
    }

    @Test func aLoadedProtocolOpensItsPageAndNotItsFlow() throws {
        let matter = try integration("matter")
        #expect(IntegrationPick(matter, in: IntegrationPickContext()) == .flow)
        #expect(IntegrationPick(matter, in: IntegrationPickContext(components: ["matter"])) == .page)
    }

    @Test func oneEntryIsEnoughForSome() {
        let single = IntegrationDescription(
            domain: "sun", name: "Sun", hasConfigFlow: true, type: .service, isSingleConfigEntry: true
        )
        #expect(IntegrationPick(single, in: IntegrationPickContext()) == .flow)
        #expect(IntegrationPick(single, in: IntegrationPickContext(configuredDomains: ["sun"])) == .alreadySetUp)
    }

    @Test(arguments: [
        ("cloud", "/config/cloud"),
        ("alexa", "/config/voice-assistants/assistants"),
        ("google_assistant", "/config/voice-assistants/assistants"),
    ])
    func whatTheCloudSetsUpOpensItsPage(domain: String, address: String) {
        let integration = IntegrationDescription(domain: domain, name: domain, type: .service)
        let cloud = IntegrationPickContext(components: ["cloud"])
        #expect(IntegrationPick(integration, in: cloud) == .address(address))
        #expect(IntegrationPick(integration, in: IntegrationPickContext()) == .yaml)
        #expect(IntegrationPick(row: integration, components: ["cloud"]) == .address("/config/cloud"))
    }

    @Test func pickingOnABrandsPageStartsTheFlow() throws {
        #expect(try IntegrationPick(row: integration("apple_tv"), components: []) == .flow)
        #expect(try IntegrationPick(row: integration("command_line"), components: []) == .yaml)
        #expect(try IntegrationPick(row: integration("raven"), components: []) == .supportedBy("roborock"))
        #expect(try IntegrationPick(row: integration("ikea"), components: []) == .page)
    }

    @Test func aStandardIsAddedThroughItsProtocol() {
        #expect(["zigbee", "zwave", "matter", "thread"].map(IntegrationProtocol.init(standard:))
            == [.zha, .zwaveJS, .matter, .unknown])
    }
}
