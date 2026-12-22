import HADashboardUIKit
import SwiftUI

/// What ``DashboardRegistriesPreviewHost`` answers the editors with: each family of requests has
/// its own answers (`RegistriesPreviewFixtures+Helpers` and its like), and a change answers `null`.
public enum RegistriesPreviewFixtures {
    public static func answer(_ request: RegistriesServerRequest) -> HADashboardValue {
        helpersAnswer(request) ?? devicesAnswer(request) ?? entriesAnswer(request) ?? entitiesAnswer(request)
            ?? .null
    }
}
