# HADashboardRuntimeKit

What a Home Assistant dashboard runs on while something shows it, with nothing in it about how it
is drawn: the live states, the registries, what a tap asks for, what a visibility condition is
checked against, and what an entity is called, reads as and looks like.

It is the part every renderer shares. `HADashboardUIKit`, in the Home Assistant app, draws with it on a phone; a watch,
a car screen or a widget draws its own way from the same context. It imports no UI framework and
no design system, builds for iOS, watchOS, tvOS and visionOS, and a lint rule and a test keep it
that way.

```
HADashboardKit (parser) ─┐
HADashboardStrategiesKit ───┼─▶ HADashboardRuntimeKit ─▶ HADashboardUIKit (SwiftUI, iOS)
HAEntityDisplayKit ─────────┘                      ─▶ the next renderer
```

## What a host hands over

Everything goes through `DashboardContext`. A card never talks to a server: it asks the context,
and whoever shows the dashboard answers.

| What | How |
|------|-----|
| Words | `DashboardStrings` (English defaults, for previews and tests) |
| An entity's icon | `DashboardEntityDescriber`, and `DashboardIconNames.normalize` for names the font renamed |
| How things are written | `DashboardWording`: the user's language and formats, the server's translations, units and time zone |
| States | `context.states.update(_:)` |
| Registries | `DashboardServerData` reads the server's answers; `context.update(hass:platformIcons:wording:)` takes its snapshot |
| The server | the context's closures: `perform`, `loadImageData`, `loadHistory`, `loadStateHistory`, `loadLogbook`, `forecasts`, `renderTemplate` (the server's `render_template`, for a markdown card), `loadStatisticsDuringPeriod`, `loadStatisticDuringPeriod` and `loadStatisticsMetadata` (the recorder's `statistics_during_period`, `statistic_during_period` and `get_statistics_metadata`, for the statistics cards; each request carries the command's fields as `message`), and the ones behind an entity's own screens |

## What a renderer hooks into

| What | How |
|------|-----|
| Moving its views with a change of states | `context.states.transaction` wraps every change |
| Making an action felt | `context.feedback` |
| An entity's colour | `presenter.themedColor(entity:override:)` answers in the terms a theme reads (`DashboardEntityColor`); the renderer's theme turns them into a colour |
| What is behind a page | `ThemePage(theme:background:)` works it out of the view's background, the dashboard's and the theme's (`lovelace-background`): a colour, pictures and gradients, and the colour see-through cards stand out on when those cannot be drawn. The renderer fetches the pictures and draws them |

`HADashboardUIKit` does all three in `DashboardContext.connectRenderer()`.

## What is in it

- `DashboardContext`, `DashboardStateStore`, `DashboardEntityObservable`: the context, and the
  states as one entity (a card observes its own, so a sensor that reports every second redraws
  one tile) or as a throttled revision for what counts across many.
- `DashboardActionRequest` and its companions: what a tap becomes once the action's own details
  are settled (`context.run`), for the host to carry out.
- `DashboardEntityPresenter`: an entity's name from the registries, the line about its state
  (written by `HAEntityDisplayKit`, the port of the frontend's formatting), its icon and its colour.
- `Server/`: `DashboardServerData`, what the home dashboard is generated from as the server
  answered it, and the names of what the frontend saves for a user.
- `Entity/`, `Cover/`, `Fan/`, `Media/`, `Vacuum/`, `Valve/`, `WaterHeater/`, `Weather/`,
  `LawnMower/`: the frontend's rules for one kind of entity, as plain functions with tests.
- `Forms/`: the frontend's selectors (`HADashboardSelector`, every type of `src/data/selector.ts`, an unknown one
  kept as written) and `ha-form` schemas (`HADashboardFormField`), read from the server's JSON, with what a form starts
  with, which required fields are empty and when a field shows.
- `Config/Flows/`: data entry flows: their steps (`DataEntryFlowStep`), what one is opened on
  (`DataEntryFlowStart`), what is asked of the server (`DataEntryFlowServerRequest`), their words
  (`DataEntryFlowWords`) and the integrations that can be set up (`IntegrationDescriptions`).
- `Startup/`: a server's startup: what it says of it (`BootstrapProgress`, `BootstrapPhase`), the state of its
  core (`ServerCoreState`), what to show of the two together (`StartupProgressView`, the frontend's
  `computeStartupProgress`), what a change of state means (`StartupTransition`), the slowest integrations
  (`IntegrationSetupTime`), and `StartupProgressTracker`, which says when to tell the user the server is starting
  and that it has started, as the frontend's startup toast does.
- `Vocabulary/`: the fixed sets of names shared with the server, as enums.

## Building and testing

`HAIconicKit`, the icon font's names, needs UIKit, so the package builds for a device platform, not
for the Mac that hosts the build:

```bash
xcodebuild build -scheme HADashboardRuntimeKit -destination "generic/platform=watchOS Simulator"
xcodebuild test -scheme HADashboardKit-Package -only-testing:HADashboardRuntimeKitTests -destination "platform=iOS Simulator,name=<a simulator>"
```
