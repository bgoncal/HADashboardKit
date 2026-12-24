import Combine
import Foundation
import HAKit

/// Everything the cards of a native dashboard draw from and act through: the live states, the
/// registries, and the way out for a tap.
///
/// A renderer hands it to its cards once, at the top of a dashboard. Whoever shows the dashboard
/// feeds it and carries out what it is asked, so a card never talks to the server itself and the
/// whole tree renders from fixtures in a preview. It knows nothing of how a dashboard is drawn:
/// the same one serves a phone, a watch or a car screen.
@MainActor
public final class DashboardContext: ObservableObject {
    /// The dashboard's own words, in the user's language.
    public let strings: DashboardStrings
    /// What the app knows about entities: their icons, how their states read.
    public let describer: DashboardEntityDescriber
    public let states: DashboardStateStore
    /// The registries as of the last time the dashboard was generated.
    @Published public private(set) var hass: HomeAssistantSnapshot
    @Published public private(set) var presenter: DashboardEntityPresenter
    @Published public private(set) var summaries: HomeSummaryCalculator
    /// How many repair issues are open. `nil` until the server has answered.
    @Published public var repairsCount: Int?
    /// How many discovered devices wait to be set up. `nil` until the server has answered.
    @Published public var discoveredDevicesCount: Int?
    /// What the server calls the actions and the integrations' triggers and conditions, once a
    /// page that says them has read them: the automation, script and trace pages share them.
    @Published public var automationWords = AutomationServerWords()

    /// Carries out a tap. Set by whoever shows the dashboard.
    public var perform: (DashboardActionRequest) -> Void = { _ in }
    /// The card or badge that was last tapped, by the name it gave ``DashboardTapSource``: what a
    /// presentation that tap leads to grows out of.
    public var lastTapSource: String?
    /// Makes an action felt, on a device that can. Set by the renderer.
    public var feedback: (DashboardFeedback) -> Void = { _ in }
    /// Fetches a picture from the server, as the bytes of its file. Set by whoever shows the
    /// dashboard.
    public var loadImageData: (DashboardImageSource) async -> Data? = { _ in nil }
    /// Reads the numbers an entity's state went through over the last hours, oldest first. Set by
    /// whoever hosts the dashboard.
    public var loadHistory: (_ entityId: String, _ hours: Int) async -> [Double] = { _, _ in [] }
    /// Reads every state an entity was in over the last hours, with when it entered each, oldest
    /// first. Set by whoever hosts the dashboard.
    public var loadStateHistory: (_ entityId: String, _ hours: Int) async -> [DashboardHistoryPoint] = { _, _ in [] }
    /// Reads the statistics the recorder keeps of an entity over the last hours, five minutes at a
    /// time, oldest first. `nil` when it keeps none of that entity. Set by whoever hosts the
    /// dashboard.
    public var loadStatistics: (_ entityId: String, _ hours: Int) async -> [DashboardStatisticsPoint]? = { _, _ in nil }
    /// Reads the recorder's statistics of several entities or external statistics over a stretch,
    /// one period at a time, oldest first, by statistic: the server's
    /// `recorder/statistics_during_period` with the request's ``DashboardStatisticsRequest/message``.
    /// `nil` when the server could not be asked. Set by whoever hosts the dashboard; read by the
    /// `statistics-graph` card.
    public var loadStatisticsDuringPeriod: (_ request: DashboardStatisticsRequest) async
        -> [String: [DashboardStatisticsPoint]]? = { _ in nil }
    /// Reads one statistic's figures over a period, by their names (`mean`, `min`, `max`,
    /// `change`): the server's `recorder/statistic_during_period` with the request's
    /// ``DashboardStatisticRequest/message``. `nil` when the server could not be asked. Set by
    /// whoever hosts the dashboard; read by the `statistic` card.
    public var loadStatisticDuringPeriod: (_ request: DashboardStatisticRequest) async
        -> [String: Double]? = { _ in nil }
    /// What the recorder says of some statistics, by statistic: the server's
    /// `recorder/get_statistics_metadata`. Set by whoever hosts the dashboard.
    public var loadStatisticsMetadata: (_ statisticIds: [String]) async
        -> [String: DashboardStatisticMetadata] = { _ in [:] }
    /// What the energy dashboard is set up to read, as of the last time the dashboard was generated.
    @Published public var energyPreferences = EnergyDashboardPreferences()
    /// The currency the server counts costs in: `EUR`.
    public var currency: String?
    /// Reads what the energy integration adds to the preferences (`energy/info`). Set by whoever hosts the
    /// dashboard; read by the energy cards.
    public var loadEnergyInfo: () async -> EnergyInfo = { EnergyInfo() }
    /// Reads what a set of entities did over the last hours, newest first, as the server's logbook
    /// tells it. Set by whoever hosts the dashboard.
    public var loadLogbook: (_ entityIds: [String], _ hours: Int) async -> [HADashboardValue] = { _, _ in [] }
    /// Fetches a picture from an address of another host's, as a browser would for a page that has
    /// it: with nothing of the user's or the server's along.
    public var loadRemoteImageData: (_ url: URL) async -> Data? = { await RemoteImageLoader.shared.data(from: $0) }
    /// The address of a piece of the server's media (`media-source://…`), to fetch it from. `nil`
    /// when the server does not have it. Set by whoever hosts the dashboard.
    public var resolveMediaAddress: (_ contentId: String) async -> String? = { _ in nil }
    /// The server's themes, which a view, a section or a card can name to be drawn in.
    public var themes = DashboardThemes() {
        didSet {
            if themes != oldValue {
                themesVersion += 1
            }
        }
    }

    /// The server's panels (`get_panels`), by their address: what a shortcut to one is called.
    @Published public internal(set) var panels: HADashboardValue?
    /// The configurations of the user's dashboards read so far to name a shortcut to one of their
    /// views, by the dashboard's address.
    @Published var dashboardConfigurations: [String: HADashboardValue] = [:]
    /// Reads the configuration of one of the user's dashboards, by its address. `nil` when it has
    /// none of its own or it could not be read.
    public var loadDashboardConfiguration: (_ urlPath: String) async -> HADashboardValue? = { _ in nil }

    /// Counts the changes to ``themes``, for what is worked out of them to know when to redo it.
    public private(set) var themesVersion = 0
    /// Everything one context did over the day before a moment, oldest first: what an action,
    /// automation or script led to. `nil` when the server could not be asked.
    public var loadLogbookContext: (_ contextId: String, _ until: Date) async -> [HADashboardValue]? = { _, _ in nil }
    /// The state an entity was in just before a moment. `nil` when it is not known.
    public var loadPreviousState: (_ entityId: String, _ before: Date) async -> String? = { _, _ in nil }
    /// What an entity has to do with, by kind: the reply of the server's `search/related`, or
    /// `nil` when it could not be read. Set by whoever hosts the dashboard.
    public var loadRelatedItems: (_ entityId: String) async -> HADashboardValue? = { _ in nil }
    /// An entity's entry in the entity registry, in full, or `nil` when it has none. Set by
    /// whoever hosts the dashboard.
    public var loadEntitySettings: (_ entityId: String) async -> HADashboardValue? = { _ in nil }
    /// The units a sensor or a number of a device class can be shown in. Set by whoever hosts
    /// the dashboard.
    public var loadConvertibleUnits: (_ domain: Domain, _ deviceClass: String) async -> [String] = { _, _ in [] }
    /// The id an entity would have if nobody had changed it, `nil` when the server cannot say.
    /// Set by whoever hosts the dashboard.
    public var loadAutomaticEntityId: (_ entityId: String) async -> String? = { _ in nil }
    /// A script as it was written: what it is for under `description`, and what it asks for
    /// before it runs under `fields`. `nil` for one the server would not show. Set by whoever
    /// hosts the dashboard.
    public var loadScriptConfiguration: (_ entityId: String) async -> HADashboardValue? = { _ in nil }
    /// Changes fields of an entity's entry in the entity registry. Answers with what went wrong,
    /// or `nil` when it worked. Set by whoever hosts the dashboard.
    public var saveEntitySettings: (_ entityId: String, _ changes: [String: HADashboardValue]) async
        -> String? = { _, _ in nil }
    /// Removes an entity's entry from the entity registry. Answers with what went wrong, or `nil`
    /// when it worked. Set by whoever hosts the dashboard.
    public var removeEntity: (_ entityId: String) async -> String? = { _ in nil }
    /// What whoever hosts the dashboard can add an entity to: a widget, a watch, a car screen. Set
    /// by them.
    public var loadAddToActions: (_ entityId: String) async -> [DashboardAddToAction] = { _ in [] }
    /// Adds an entity to what one of those actions names. Set by whoever hosts the dashboard.
    public var performAddToAction: (_ action: DashboardAddToAction, _ entityId: String) -> Void = { _, _ in }
    /// Follows a weather entity's forecast of one type (`daily`, `hourly`, `twice_daily`) for as
    /// long as the stream is read: each element is the whole forecast, as the server sends it. Set
    /// by whoever hosts the dashboard.
    public var forecasts: (_ entityId: String, _ type: String) -> AsyncStream<[HADashboardValue]> = { _, _ in
        AsyncStream { $0.finish() }
    }

    /// Follows a to-do list's items for as long as the stream is read: each element is every item,
    /// in the list's order, as the server sends them. Set by whoever hosts the dashboard.
    public var todoItems: (_ entityId: String) -> AsyncStream<[HADashboardValue]> = { _ in
        AsyncStream { $0.finish() }
    }

    /// Moves an item of a to-do list after another one, or to the top with none. Set by whoever
    /// hosts the dashboard; the error to say when it failed.
    public var moveTodoItem: (_ entityId: String, _ uid: String, _ previousUid: String?) async -> String? = { _, _, _ in
        nil
    }

    /// Follows a calendar's events over a stretch for as long as the stream is read: each element
    /// is every event, as the server sends them. Set by whoever hosts the dashboard.
    public var calendarEvents: (_ entityId: String, _ start: Date, _ end: Date) -> AsyncStream<[HADashboardValue]> = {
        _, _, _ in AsyncStream { $0.finish() }
    }

    /// Follows the timers of a timer list for as long as the stream is read
    /// (`timer_list/item/subscribe`): each element is every timer, the list's `timers` message with
    /// each `change` applied, as the server sends them. Set by whoever hosts the dashboard.
    public var timerListTimers: (_ entityId: String) -> AsyncStream<[HADashboardValue]> = { _ in
        AsyncStream { $0.finish() }
    }

    /// Creates, changes or removes an event. Set by whoever hosts the dashboard; the error to say
    /// when it failed.
    public var changeCalendarEvent: (_ action: CalendarEventAction) async -> String? = { _ in nil }

    /// Has the server render a template, and render it again whenever what it reads changes, for
    /// as long as the stream is read: the server's `render_template`. The stream finishes without
    /// a result when the server cannot render it. Set by whoever hosts the dashboard.
    public var renderTemplate: (_ request: DashboardTemplateRequest) -> AsyncStream<DashboardTemplateResult> = { _ in
        AsyncStream { $0.finish() }
    }

    /// What each template last rendered to, by its request's ``DashboardTemplateRequest/cacheKey``:
    /// what a card shown again starts from while the server renders it again, as the frontend's
    /// markdown card keeps its `templateCache`.
    public var renderedTemplates: [String: String] = [:]

    private var updateEntityIds: [String] = []

    /// `UpdateEntityFeature.INSTALL`.
    private static let updateInstallFeature = 1

    public init(
        hass: HomeAssistantSnapshot = HomeAssistantSnapshot(),
        states: DashboardStateStore? = nil,
        strings: DashboardStrings = DashboardStrings(),
        describer: DashboardEntityDescriber = DashboardEntityDescriber(),
        wording: DashboardWording = DashboardWording()
    ) {
        self.states = states ?? DashboardStateStore()
        self.strings = strings
        self.describer = describer
        self.hass = hass
        self.presenter = DashboardEntityPresenter(
            hass: hass,
            strings: strings,
            describer: describer,
            wording: wording
        )
        self.summaries = HomeSummaryCalculator(hass: hass)
        self.updateEntityIds = Self.updateEntityIds(in: hass)
    }

    /// Takes the registries a dashboard was just generated from.
    public func update(
        hass: HomeAssistantSnapshot,
        platformIcons: HADashboardValue? = nil,
        wording: DashboardWording
    ) {
        presenter = DashboardEntityPresenter(
            hass: hass,
            strings: strings,
            describer: describer,
            platformIcons: platformIcons,
            wording: wording
        )
        summaries = HomeSummaryCalculator(hass: hass)
        updateEntityIds = Self.updateEntityIds(in: hass)
        self.hass = hass
    }

    /// An entity's full name, as the dashboards write it, for whoever has something to say about
    /// that entity outside a card.
    public func entityName(_ entityId: String) -> String {
        presenter.name(entityId: entityId, entity: states.entity(entityId))
    }

    // MARK: - Acting on a tap

    /// A tap on something with a double-tap action, waiting to know whether a second one follows:
    /// what was tapped, the single tap's action, which runs when none does, and whether the tap
    /// was already felt.
    private var pendingTap: (key: String, task: Task<Void, Never>, wasFelt: Bool)?

    /// How long a tap waits for a second one where a double tap does something: the frontend's
    /// `action-handler` waits 250 ms.
    static let doubleTapInterval: Duration = .milliseconds(250)

    /// Runs what a card's configuration says a tap does.
    ///
    /// Where the tap has to wait to know it is not the first of two, it is felt at once all the
    /// same when its action is one that is felt: a touch felt a quarter of a second after the
    /// finger feels late. Whichever action runs in the end is then not felt a second time.
    ///
    /// - Parameters:
    ///   - action: the configured action. `nil` runs `fallback`, the card type's default.
    ///   - entityId: the card's entity, for the actions that are about "this entity".
    ///   - origin: what was tapped, for an action that goes somewhere.
    ///   - doubleTap: the configured `double_tap_action`. Where it does something, a tap waits
    ///     to see whether a second follows, as in the frontend: two taps run it instead.
    public func run(
        _ action: HADashboardAction?,
        entityId: String? = nil,
        fallback: HADashboardAction = .none,
        from origin: DashboardNavigationOrigin = .card,
        doubleTap: HADashboardAction?
    ) {
        guard let doubleTap, doubleTap.isActionable else {
            run(action, entityId: entityId, fallback: fallback, from: origin)
            return
        }
        let key = "\(entityId ?? "")|\(String(describing: action))|\(String(describing: doubleTap))"
        if let pendingTap, pendingTap.key == key {
            pendingTap.task.cancel()
            self.pendingTap = nil
            run(doubleTap, entityId: entityId, fallback: .none, from: origin, isFelt: !pendingTap.wasFelt)
            return
        }
        let felt = feedback(for: action ?? fallback, entityId: entityId)
        if let felt {
            feedback(felt)
        }
        let task = Task { [weak self] in
            try? await Task.sleep(for: Self.doubleTapInterval)
            guard let self, !Task.isCancelled else {
                return
            }
            if pendingTap?.key == key {
                pendingTap = nil
            }
            run(action, entityId: entityId, fallback: fallback, from: origin, isFelt: felt == nil)
        }
        pendingTap = (key, task, felt != nil)
    }

    /// Runs what a card's configuration says a tap does.
    ///
    /// - Parameters:
    ///   - action: the configured action. `nil` runs `fallback`, the card type's default.
    ///   - entityId: the card's entity, for the actions that are about "this entity".
    ///   - origin: what was tapped, for an action that goes somewhere.
    public func run(
        _ action: HADashboardAction?,
        entityId: String? = nil,
        fallback: HADashboardAction = .none,
        from origin: DashboardNavigationOrigin = .card
    ) {
        run(action, entityId: entityId, fallback: fallback, from: origin, isFelt: true)
    }

    /// What running an action is felt as, or `nil` for one that is not felt: one that does
    /// nothing, leaves the app, or is about an entity the card does not have.
    ///
    /// A tap that acts is felt, as in the frontend's `handleAction`. So is one that opens an
    /// entity's details or another page of the app (an area's card opening its area, a summary
    /// opening its panel), which the frontend has no feedback for: what comes up over the dashboard
    /// is what the tap brought. A question asked before an action runs is felt as a warning.
    func feedback(for action: HADashboardAction, entityId: String?) -> DashboardFeedback? {
        switch action {
        case let .confirmed(action, confirmation):
            if let userId = hass.user?.id, confirmation.exemptedUserIds.contains(userId) {
                return feedback(for: action, entityId: entityId)
            }
            return .warning
        case let .moreInfo(actionEntityId):
            return (actionEntityId ?? entityId) == nil ? nil : .tap
        case .toggle:
            return entityId == nil ? nil : .tap
        case .navigate, .performAction:
            return .tap
        case .none, .unknown, .url, .assist, .fireDomEvent:
            return nil
        }
    }

    /// Runs an action.
    ///
    /// - Parameter isFelt: whether the action is made felt as it runs. Not when the tap that
    ///   asked for it was felt already, while it waited to know it was not a double tap.
    private func run(
        _ action: HADashboardAction?,
        entityId: String?,
        fallback: HADashboardAction,
        from origin: DashboardNavigationOrigin,
        isFelt: Bool
    ) {
        let action = action ?? fallback
        // One that only asks is felt here; what the yes runs is felt when it does.
        if isFelt, let felt = feedback(for: action, entityId: entityId) {
            feedback(felt)
        }
        switch action {
        case .none:
            break
        case let .unknown(name):
            // Said, rather than swallowed or swapped for another action.
            perform(.unsupported(action: name))
        case let .confirmed(action, confirmation):
            // The frontend's `handleAction`: asked, unless the user is one of those who are not.
            if let userId = hass.user?.id, confirmation.exemptedUserIds.contains(userId) {
                // Felt above, as the action it is for this user.
                run(action, entityId: entityId, fallback: .none, from: origin, isFelt: false)
            } else {
                perform(.confirm(DashboardConfirmationRequest(
                    action: action,
                    entityId: entityId,
                    confirmation: confirmation,
                    origin: origin
                )))
            }
        case let .moreInfo(actionEntityId):
            if let entityId = actionEntityId ?? entityId {
                perform(.moreInfo(entityId: entityId))
            }
        case .toggle:
            if let entityId {
                perform(.toggle(entityId: entityId))
            }
        case let .navigate(path, _):
            perform(.navigate(path: path, origin: origin))
        case let .url(path):
            perform(.openURL(path))
        case let .performAction(call):
            perform(.performAction(call))
        case .assist:
            perform(.assist)
        case let .fireDomEvent(event):
            perform(.homePanel(event))
        }
    }

    /// Runs an action that was waiting for a yes.
    public func confirm(_ request: DashboardConfirmationRequest) {
        run(request.action.unconfirmed, entityId: request.entityId, from: request.origin)
    }

    /// What to ask before running an action: its own question, or the frontend's about the action.
    public func confirmationText(for request: DashboardConfirmationRequest) -> String {
        request.confirmation.text ?? strings.confirmAction(request.actionName)
    }

    /// Calls an action on one entity, which is what a card's own controls do.
    public func callService(
        domain: Domain,
        service: Service,
        entityId: String,
        data: [String: HADashboardValue] = [:]
    ) {
        perform(.performAction(HADashboardServiceCall(
            domain: domain.rawValue,
            service: service.rawValue,
            target: ["entity_id": .string(entityId)],
            data: data.isEmpty ? nil : .object(data)
        )))
    }

    /// The domain of the actions that work on an entity of any kind.
    private static let anyEntityDomain = "homeassistant"

    /// Turns an entity on or off whatever its domain, for the controls that are not about one kind
    /// of entity.
    public func setPower(_ isOn: Bool, entityId: String) {
        setPower(isOn, entityIds: [entityId])
    }

    /// Turns several entities on or off in one call, so that they change together.
    public func setPower(_ isOn: Bool, entityIds: [String]) {
        perform(.performAction(HADashboardServiceCall(
            domain: Self.anyEntityDomain,
            service: (isOn ? Service.turnOn : Service.turnOff).rawValue,
            target: ["entity_id": HADashboardValue(entityIds)]
        )))
    }

    // MARK: - Reading the home

    /// What visibility conditions are checked against.
    ///
    /// - Parameter viewColumns: how many columns the view the condition sits in has room for.
    ///   - now: the moment `time` conditions are checked against.
    public func conditionContext(
        viewColumns: Int?,
        entityId: String? = nil,
        now: Date = Date()
    ) -> HADashboardConditionContext {
        let states = states.snapshot
        return HADashboardConditionContext(
            state: { states[$0]?.state },
            attribute: { entityId, attribute in
                guard let value = states[entityId]?.attributes.dictionary[attribute], !(value is NSNull) else {
                    return nil
                }
                return HADashboardValue(any: value).stringValue ?? String(describing: value)
            },
            viewColumns: viewColumns,
            userId: hass.user?.id,
            entityId: entityId,
            now: now
        )
    }

    /// How many updates are waiting to be installed: the frontend's `countInstallableUpdates`.
    public var installableUpdateCount: Int {
        updateEntityIds.filter { entityId in
            guard let entity = states.entity(entityId), entity.state == "on" else {
                return false
            }
            let features = (entity.attributes.dictionary["supported_features"] as? NSNumber)?.intValue ?? 0
            return features & Self.updateInstallFeature != 0
        }.count
    }

    private static func updateEntityIds(in hass: HomeAssistantSnapshot) -> [String] {
        hass.entityIds.filter { entityId in
            DashboardEntityState.domain(of: entityId) == "update" && hass.entities[entityId]?.isHidden != true
        }
    }
}
