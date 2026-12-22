import Foundation

/// Follows a server's startup for whoever says it is starting, and then that it has started: what
/// the frontend's `disconnect-toast-mixin` does around its startup toast.
///
/// The host tells it what happens (the core's state as it changes, each message of the
/// `subscribe_bootstrap_progress` subscription, the details opened and closed, the notice
/// dismissed) and reads from it what to do: the ``notice`` to show, and the ``subscription`` to
/// hold.
public struct StartupProgressTracker: Equatable, Sendable {
    /// Whether the user administers the server (`user.is_admin`); the others are not offered the
    /// details.
    public var isAdmin: Bool
    /// The state the core was last said to be in; `nil` before it was said.
    public private(set) var coreState: ServerCoreState?
    /// The progress the server last sent of the startup that is followed.
    public private(set) var progress: BootstrapProgress?
    /// What to say now; `nil` for nothing.
    public private(set) var notice: StartupNotice?
    /// The subscription to the server's progress to hold: another number each time it is to be
    /// started again, `nil` when there is none to hold.
    public private(set) var subscription: Int?

    private var subscriptions = 0
    /// Whether the server is said to be starting, were the details not open over it.
    private var isShown = false
    /// Whether the core runs while the last of its progress, with what failed, is yet to come.
    private var isFinishPending = false
    private var isShowingDetails = false
    /// Whether the server refused the subscription, as one from before it had it does.
    private var isRefused = false

    public init(isAdmin: Bool = false) {
        self.isAdmin = isAdmin
    }

    /// Whether the notice offers to open the details.
    public var offersDetails: Bool {
        isAdmin
    }

    /// The core is in a state: the one it was in when the app connected, or the one it went into.
    public mutating func coreStateChanged(to state: ServerCoreState) {
        let transition = StartupTransition(from: coreState, to: state)
        coreState = state
        switch transition {
        case .show: show()
        case .finish: requestFinish()
        case .none: break
        }
    }

    /// The server sent a message of the subscription.
    public mutating func received(_ progress: BootstrapProgress) {
        guard subscription != nil else {
            return
        }
        self.progress = progress
        if isFinishPending, progress.phase == .running {
            finish()
        }
    }

    /// The server refused the subscription: a core from before it had it. It will send no last
    /// word to wait for.
    public mutating func subscriptionRefused() {
        guard subscription != nil else {
            return
        }
        isRefused = true
        if isFinishPending {
            finish()
        }
    }

    /// The details were opened: a notice would show over them, so there is none while they are.
    public mutating func detailsOpened() {
        isShowingDetails = true
        notice = nil
    }

    public mutating func detailsClosed() {
        isShowingDetails = false
        updateNotice()
    }

    /// The notice was dismissed, or the time it is said for is over. The subscription is kept,
    /// so that what is said once the server has started still counts what failed late.
    public mutating func noticeDismissed() {
        isShown = false
        notice = nil
    }

    private mutating func show() {
        progress = nil
        isFinishPending = false
        isRefused = false
        isShown = true
        subscriptions += 1
        subscription = subscriptions
        updateNotice()
    }

    private mutating func updateNotice() {
        if isShown, !isShowingDetails {
            notice = .starting
        }
    }

    /// The core can run before the last of its progress, with what failed, arrives.
    private mutating func requestFinish() {
        if progress?.phase == .running || isRefused {
            finish()
        } else {
            isFinishPending = true
        }
    }

    private mutating func finish() {
        isFinishPending = false
        isShown = false
        subscription = nil
        notice = isShowingDetails ? nil : .started(issues: progress?.failed.count ?? 0)
    }
}
