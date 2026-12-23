import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The repositories and the registries as their pages list them (`ha-config-apps-repositories.ts`,
/// `ha-config-apps-registries.ts`).
struct AppRepositoriesTests {
    private static let repositories = AppRepository.list(from: [
        ["slug": "core", "name": "Official apps", "source": "core"],
        ["slug": "zz", "name": "zeta apps", "source": "https://example.com/zz"],
        ["slug": "local", "name": "Local apps", "source": "local"],
        ["slug": "aa", "name": "Alpha", "source": "https://example.com/aa"],
        ["slug": "a0d7b954", "name": "Community", "source": "https://github.com/hassio-addons/repository"],
        ["slug": "5c53de3b", "name": "ESPHome", "source": "https://github.com/esphome/home-assistant-addon"],
        ["slug": "d5369777", "name": "Music Assistant", "source": "https://github.com/music-assistant/r"],
        ["slug": "bb", "name": "beta", "source": "https://example.com/bb"],
    ])

    @Test func onlyTheAddedRepositoriesAreManaged() {
        #expect(Self.repositories.count == 8)
        #expect(AppRepository.added(in: Self.repositories).map(\.slug) == ["aa", "bb", "zz"])
        #expect(AppRepository.list(from: .null).isEmpty)
    }

    @Test func aRepositoryAnInstalledAppComesFromIsUsed() {
        let installed = SupervisorApp.list(from: ["addons": [["slug": "aa_tool", "repository": "aa"]]])
        #expect(Self.repositories.filter { $0.isUsed(by: installed) }.map(\.slug) == ["aa"])
        #expect(!Self.repositories.contains { $0.isUsed(by: []) })
    }

    @Test func theBuiltInRepositoriesAreTheFrontends() {
        #expect(AppBuiltInRepository.allCases.map(\.rawValue)
            == ["core", "local", "a0d7b954", "5c53de3b", "d5369777", "unknown"])
        #expect(AppBuiltInRepository(slug: "a0d7b954") == .community)
        #expect(AppBuiltInRepository(slug: "0a1b2c3d") == .unknown)
    }

    @Test func theRegistriesAreListedByHost() {
        let registries = ContainerRegistry.list(from: ["registries": [
            "registry.example.com:5000": ["username": "home"], "GHCR.io": ["username": "someone"], "docker.io": [:],
        ]])
        #expect(registries == [
            ContainerRegistry(host: "docker.io", username: ""),
            ContainerRegistry(host: "GHCR.io", username: "someone"),
            ContainerRegistry(host: "registry.example.com:5000", username: "home"),
        ])
        #expect(ContainerRegistry.list(from: ["registries": [:]]).isEmpty)
    }

    @Test func aLoginNeedsEveryField() {
        #expect(ContainerRegistryLogin(host: "a", username: "b", password: "c").isComplete)
        #expect(!ContainerRegistryLogin(host: "", username: "b", password: "c").isComplete)
        #expect(!ContainerRegistryLogin(host: "a", username: "", password: "c").isComplete)
        #expect(!ContainerRegistryLogin(host: "a", username: "b", password: "").isComplete)
    }
}
