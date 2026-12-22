import Foundation
import HADashboardUIKit

/// What a server answers the pages of this group with, in previews, tests and the demo app.
public enum SystemPagesMachineFixtures {
    /// The answers DashboardSystemPagesPreviewHost starts with.
    public static var preview: SystemPagesPreviewAnswers {
        SystemPagesPreviewAnswers(answers: [:], subscriptionMessages: [:])
    }
}
