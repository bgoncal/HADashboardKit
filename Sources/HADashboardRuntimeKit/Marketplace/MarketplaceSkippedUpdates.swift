import Foundation

/// The updates someone skipped. The skip is kept on the update entity, whose device names the
/// repository (`skippedUpdateRepositories`, `applySkippedUpdates`).
public enum MarketplaceSkippedUpdates {
    private static let integration = "marketplace"

    /// The ids of the repositories whose newest version was skipped.
    ///
    /// - Parameters:
    ///   - entityDevices: The device of each entity.
    ///   - platforms: The integration of each entity.
    ///   - devices: The answer to `config/device_registry/list`.
    ///   - attributes: The state attributes of an entity.
    public static func repositoryIds(
        entityDevices: [String: String],
        platforms: [String: String],
        devices: HADashboardValue,
        attributes: (String) -> [String: HADashboardValue]?
    ) -> Set<String> {
        let skippedDevices = Set(entityDevices.compactMap { entityId, deviceId -> String? in
            guard platforms[entityId] == integration, entityId.hasPrefix("update."),
                  let attributes = attributes(entityId),
                  let latest = MarketplaceRepository.text(attributes["latest_version"]),
                  attributes["skipped_version"]?.stringValue == latest else {
                return nil
            }
            return deviceId
        })
        guard !skippedDevices.isEmpty else {
            return []
        }
        return Set((devices.arrayValue ?? []).compactMap { device in
            device["id"]?.stringValue.flatMap { skippedDevices.contains($0) ? repositoryId(of: device) : nil }
        })
    }

    private static func repositoryId(of device: HADashboardValue) -> String? {
        (device["identifiers"]?.arrayValue ?? []).lazy.compactMap { identifier -> String? in
            let pair = identifier.arrayValue ?? []
            guard pair.count > 1, pair[0].stringValue == integration else {
                return nil
            }
            return MarketplaceRepository.text(pair[1])
        }.first
    }
}

public extension [MarketplaceRepository] {
    /// The repositories, where a skipped update leaves one installed. A restart it waits for is
    /// still needed, so that status stays.
    func applyingSkippedUpdates(_ skipped: Set<String>) -> [MarketplaceRepository] {
        map { repository in
            guard repository.hasUpdate, skipped.contains(repository.id) else {
                return repository
            }
            var repository = repository
            repository.isUpdateSkipped = true
            repository.hasUpdate = false
            if repository.status == .pendingUpgrade {
                repository.status = .installed
            }
            return repository
        }
    }
}
