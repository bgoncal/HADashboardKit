# HADashboardKit

[Home Assistant](https://www.home-assistant.io/) dashboards in Swift, from the configuration to the
screen, one product per layer. Take only the layers you need: a product's dependencies are fetched
only when it is used.

| Product | What it does | Platforms |
|---|---|---|
| `HADashboardKit` | Reads a dashboard (Lovelace) configuration into a typed model. Nothing else. | all |
| `HAEntityDisplayKit` | Writes an entity's state and attributes as the frontend does. | all |
| `HAFrontendStringsKit` | The frontend's own strings, each by its key, in the language the host has translations for. | all |
| `HADashboardStrategiesKit` | Generates the dashboards the frontend generates: the home overview, areas, summaries. | all |
| `HADashboardRuntimeKit` | What a dashboard runs on, without drawing it: states, the rules of each kind of entity, the server's answers. | iOS, watchOS, tvOS, visionOS |
| `HADashboardUIKit` | Draws a dashboard with SwiftUI, cards, features and more-info. | iOS |
| `HADashboardPanelsKit` | The built-in pages beside the dashboards: calendar, to-do lists, energy, history, logbook, map, settings pages. | iOS |
| `HADashboardTVKit` | Draws a dashboard on an Apple TV: tiles for the remote's focus, and an entity's details. | tvOS |
| `HADashboardWatchKit` | Draws a dashboard on an Apple Watch: tiles for the wrist, and what leads to another page. | watchOS |

Every layer is developed here and used by the
[Home Assistant app for Apple platforms](https://github.com/home-assistant/iOS); none of them knows
anything about that app, so any project can add them as they are. Their own documentation is in
`Docs/`, and each layer has a demo app in `Examples/`. The drawing layers use [HADesignSystemKit](https://github.com/bgoncal/HADesignSystemKit),
[HAIconicKit](https://github.com/bgoncal/HAIconicKit) and [HAVocabularyKit](https://github.com/bgoncal/HAVocabularyKit).

The rest of this page is about the parser:

- **Feature agnostic.** It knows what a dashboard configuration is, not what any app does with
  one. Nothing in it is about a screen, a setting or a product feature.
- **Purpose agnostic.** It does not draw, lay out, localize, talk to a server or generate
  dashboards. The model says what the configuration says, with the frontend's defaults filled in.
  What to do with it is yours to decide: a SwiftUI renderer, a widget, a list of the entities a
  dashboard uses, a check that a dashboard can be shown.

## Requirements

iOS 16.4, macOS 13, tvOS 17, watchOS 9, visionOS 1. Swift 5.9 or newer. The parser's only
dependencies are Foundation and [Yams](https://github.com/jpsim/Yams) (for YAML).

## Adding it to a project

**In Xcode:** File › Add Package Dependencies…, enter `https://github.com/bgoncal/HADashboardKit`.

**In a `Package.swift`:**

```swift
dependencies: [
    .package(url: "https://github.com/bgoncal/HADashboardKit.git", from: "0.6.0"),
],
targets: [
    .target(name: "MyTarget", dependencies: ["HADashboardKit"]),
]
```

## Quick start

```swift
import HADashboardKit

let dashboard = try HADashboardParser.dashboard(yaml: """
views:
  - title: Home
    type: sections
    sections:
      - cards:
          - type: heading
            heading: Living room
          - type: tile
            entity: light.ceiling
          - type: custom:mushroom-light-card
            entity: light.lamp
""")

for view in dashboard.views {
    for card in view.allCards {
        switch card.content {
        case let .heading(heading):
            print("heading:", heading)
        case let .tile(tile):
            print("tile for", tile.entity)
        case .unknown:
            // No model for this type. It is still here, with what was written.
            print("unknown:", card.type, card.raw)
        default:
            break
        }
    }
}
```

## Where a dashboard comes from

Every source becomes a `HADashboardValue` tree first (the shape YAML and JSON share), so there is
one parser whatever the dashboard came from:

```
YAML text ─┐
JSON reply ─┼─▶ HADashboardValue ─▶ HADashboardParser ─▶ HADashboard ─▶ you
in memory  ─┘                                             └ HADashboardView
                                                            └ HADashboardSection
                                                              └ HADashboardCard
```

```swift
let dashboard = try HADashboardParser.dashboard(yaml: text)    // a dashboard written by hand
let dashboard = try HADashboardParser.dashboard(json: data)    // the `lovelace/config` WebSocket reply
let dashboard = try HADashboardParser.dashboard(from: value)   // a `HADashboardValue` built in memory
let view = HADashboardParser.view(from: value)                 // one view
let card = HADashboardParser.card(from: value)                 // one card
let card = try HADashboardParser.card(yaml: text)
```

The package does not fetch anything. Ask your server for a dashboard however you talk to it (the
`lovelace/config` WebSocket command, for example with
[HAKit](https://github.com/home-assistant/HAKit)) and hand the reply to the parser.

## What the parser promises

- **It never fails on what is inside a dashboard.** It only throws when the document is not a
  dashboard at all (`HADashboardParserError`: invalid YAML, invalid JSON, or not a mapping).
- **It never drops what it does not know.** A card, badge, feature, row or element type with no
  model is kept in its place as `.unknown`, with its `type` and its whole configuration in `raw`.
  An unknown action or condition is `.unknown` too. `HADashboardCard.unknownTypes` and
  `HADashboardView.unknownCardTypes` list what was not read into the typed model. They say what
  the *parser* has no model for, never what a renderer can or cannot draw.
- **A missing option takes the frontend's default**, and deprecated spellings are read into the
  current ones, so you only look at one: a tile's `name`, `hide_state` and `state_content` arrive
  as `primary` and `secondary`.
- **Views, sections, cards, badges, features and rows keep their raw configuration** (`raw`), for
  the options the typed model does not carry.

## What is modelled

Everything a dashboard's configuration can hold. The model mirrors the frontend's configuration
types and is named after them (`HADashboardTileCard` is `TileCardConfig`), and the tests hold it
to the frontend's own list of them, option by option (see [Keeping up with the
frontend](#keeping-up-with-the-frontend)).

- **Cards:** every card the frontend can build. `heading`, `tile`, `area`, `home-summary`,
  `shortcut`, `repairs`, `updates`, `discovered-devices`, `markdown`, `empty-state`,
  `conditional`, `picture`, `picture-entity`, `picture-glance`, `picture-elements`,
  `media-control`, `entities`, `entity-filter`, `vertical-stack`, `horizontal-stack`, `grid`,
  `button`, `entity`, `glance`, `gauge`, `light`, `thermostat`, `humidifier`, `sensor`,
  `weather-forecast`, `clock`, `date`, `calendar`, `todo-list`, `timer-list`, `toggle-group`,
  `alert`, `alarm-panel`, `logbook`, `history-graph`, `statistic`, `statistics-graph`,
  `distribution`, `map`, `iframe`, `plant-status`, `error`, `starting`, `recovery-mode`, and the
  energy dashboard's cards (`energy-…`, `power-…`, `water-…`, `gas-…`), which share one model
  (`HADashboardEnergyCard`) that says which of them it is.
- **Rows of an `entities` card:** entity rows, `divider`, `section`, `text`, `weblink`, `button`,
  `buttons`, `attribute`, `conditional`, `cast` and `perform-action` (`call-service`), all in
  order in `HADashboardEntitiesCard.rows`, with the card's `header` and `footer` (`picture`,
  `buttons`, `graph`).
- **Elements of a `picture-elements` card:** `state-badge`, `state-icon`, `state-label`,
  `service-button`, `icon`, `image` and `conditional`, as `HADashboardElement`.
- **Badges:** `entity`, `shortcut`, `alert`, `state-label`, `entity-filter`, `power-total`,
  `water-total`, `gas-total`; heading badges `entity` and `button`.
- **Card features:** all of them, as `HADashboardCardFeature`: what it is (`kind`) and the
  options the frontend gives that kind (the choices it is limited to, its style, its range…).
- **Views:** `sections`, `panel`, `masonry`, `sidebar`, with their headers, footers, badges,
  sidebars, backgrounds, themes and who may see them. **Sections** with their background, spans,
  badges and the sections inside them.
- **Actions** (`tap_action` and friends) with the confirmation they ask for, **visibility
  conditions** (`state`, `numeric_state`, `screen`, `view_columns`, `user`, `time`, `location`,
  `and`, `or`, `not`), **grid options** and **strategy references** (the `strategy:` mapping of a
  generated dashboard or view, as written).

An option that is one of a fixed list of words is an enum with an `unknown` case, so a word a
newer frontend adds is told apart from the option having been left out.

## Visibility conditions

Conditions are the one piece of behaviour beside the model. `isMet(in:)` answers whether a
condition holds for facts you hand it; it reads no state of its own and decides nothing about what
a hidden card becomes.

```swift
let context = HADashboardConditionContext(
    state: { entityId in states[entityId]?.state },
    screenWidth: 390,
    userId: currentUserId,
    now: Date()
)
let visible = view.allCards.filter { $0.visibility.areMet(in: context) }
```

A `time` condition needs `now` (and takes the days of the week from `calendar`, the current one
unless you say otherwise); without it no `time` condition holds. A `location` condition is read
and never holds: telling where the user is takes their person, its zones and the registries,
which this package does not have. Conditions the server checks (`sun`, `template`…) are
`.unknown` with their configuration, and never hold either.

## What is not here

| Concern | Whose it is |
|---------|-------------|
| Reading a dashboard from a server | yours |
| Drawing, colours, icons, words | your renderer |
| How big a card is in a grid when its configuration does not say | your renderer (`HADashboardGridOptions.merged(over:)` puts what the configuration says over your defaults) |
| Generating the built-in dashboards (the frontend's strategies) | a strategy resolver of your own: it produces a `HADashboardValue`, which this package parses like any other |

## Keeping up with the frontend

`Scripts/frontend_schema.py` reads the configuration types out of a checkout of
[home-assistant/frontend](https://github.com/home-assistant/frontend): every type of card,
badge, feature, row, element, view and section it can build, and every option each of its
configuration interfaces declares.

```bash
python3 Scripts/frontend_schema.py ~/frontend > Tests/HADashboardKitTests/Fixtures/frontend-schema.json
swift test
```

The result is a fixture the tests check the model against (`SchemaCoverageTests`,
`VocabularyTests`). After a frontend release, run the script on it and the tests name what the
release added:

- a type with no case (`everyCardTypeHasAModel`, and the same for badges, features, rows…),
- an interface no file reads, or an option of an interface that its file does not read
  (`everyOptionOfAnInterfaceIsRead`),
- a word an enum has no case for (`theFrontendsWordsAreCases`).

`Tests/HADashboardKitTests/Fixtures/schema-models.json` says which source files read each
interface, and lists the few options no model has to read, each with why. It is kept by hand:
a new interface goes there with the file that models it.

The fixture in the repository was read from frontend 20261125.6.

## Adding a card type

1. Add its configuration struct under `Sources/HADashboardKit/Model/Cards`, with an `init(value:)`
   that reads every option its interface declares.
2. Add a case to `HADashboardCardContent` and map its `type` there.
3. Name the file under its interface in `schema-models.json`.

That is the whole change. Its size in a grid, how it is drawn and what words it shows belong to
whoever renders it.

## Building and testing

The parser and the other Foundation layers build with SwiftPM anywhere:

```bash
swift build --target HADashboardKit
```

Every layer's tests, snapshots included, run in an iOS simulator. The snapshot references are recorded
on an iPhone 17 running iOS 27.0, as in CI:

```bash
xcodebuild test -scheme HADashboardKit-Package -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.0'
```

The tests hold the parser to what this page promises: the same model from YAML, JSON and values,
nothing unknown dropped, the frontend's defaults and migrations, every type the frontend can
build in its case, every option its interfaces declare read, and visibility conditions that hold
when the frontend's would.

## License

Apache 2.0, see [LICENSE.md](LICENSE.md).
