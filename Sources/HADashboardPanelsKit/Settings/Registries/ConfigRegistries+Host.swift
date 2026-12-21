import HADashboardUIKit
import SwiftUI

extension ConfigRegistries {
    /// Reads the registries from the server, all three. `nil` when one could not be read.
    @MainActor
    static func load(from host: some DashboardPanelsHost) async -> ConfigRegistries? {
        guard let devices = await host.config(.devices, ConfigDevice.list(from:)),
              let entities = await host.config(.entities, ConfigEntity.list(from:)),
              let entries = await host.config(.configEntries(types: []), ConfigEntry.list(from:)) else {
            return nil
        }
        return ConfigRegistries(devices: devices, entities: entities, configEntries: entries)
    }
}
