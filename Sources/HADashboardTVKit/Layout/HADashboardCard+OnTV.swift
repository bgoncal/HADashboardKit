#if os(tvOS)
extension HADashboardCard {
    /// Whether the card has a place on a television. The summaries of repairs, updates and discovered
    /// devices only lead to settings pages, which are not there.
    var isOnTV: Bool {
        switch content {
        case .repairs, .updates, .discoveredDevices: false
        default: true
        }
    }

    var isHeading: Bool {
        if case .heading = content {
            return true
        }
        return false
    }
}
#endif
