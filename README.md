# Home

<img src="assets/icon/app_icon.png" width="96" alt="Home app icon">

A home maintenance app for **macOS and iPhone**: what needs doing, what was done and when, who did it, and what they quoted. It works offline and syncs through your own server.

Everything hangs off a **thing**: a water heater, a car, the set of filters around the house. The screenshots show an invented home.

![Things on the left, one thing in the middle, the timeline on the right](screenshots/mac.png)

## What it does

**Things.** Whatever is broken or aging comes first, under *Needs a decision*. The rest is *In good shape*, with the next job on each.

**Estimates side by side.** Each quote has its price, how long the fix should last, and what paying for it would put off. Pick one and it becomes a todo, or leave the thing in the backlog with a reason.

**Jobs that repeat.** A filter or an oil change gets a countdown ring. Marking it done writes the log entry and sets the next date.

![Filters, with countdown rings and the dates each was changed](screenshots/mac-filters.png)

**Timeline.** What is coming up is above today, and what happened is below, across every thing or just one.

**Businesses.** Who worked on what, how to reach them, what they were paid, and whether you would use them again.

**What happened?** Type a line such as *Changed the air filters yesterday*, check how it was read, and save it as done, a todo, or a note.

| Things | One thing | Timeline | What happened? |
|---|---|---|---|
| ![Things](screenshots/things.png) | ![One thing](screenshots/thing.png) | ![Timeline](screenshots/timeline.png) | ![What happened?](screenshots/quick-entry.png) |

## MCP server

`scripts/home_mcp.mjs` lets an MCP client such as Claude Code read and change the same data, by talking to the running macOS app on this computer. It needs Node and nothing else.

```json
{"mcpServers": {"home": {"command": "node", "args": ["scripts/home_mcp.mjs"]}}}
```

It can list what needs doing, search, open a thing, add or edit any record, mark a todo done, and delete a record. Deleted rows are marked as deleted in the database, not erased.

## Setup

The app needs three sibling folders beside it. [`ethan_ui`](https://github.com/ethanp/ethan_ui) and [`ethan_utils`](https://github.com/ethanp/ethan_utils) are the interface kit and Dart helpers. `ethan_sync` is the sync layer over [PowerSync](https://www.powersync.com). It is not public yet, so you can read this source but not build it without that folder.

1. Run Postgres, PowerSync and PostgREST. `db/` has the schema, the sync rules and the ports.
2. Copy `.env.example` to `.env` and fill it in. It is ignored by git.
3. To run on an iPhone, put `DEVELOPMENT_TEAM = <your Apple team id>` in `ios/Flutter/Signing.xcconfig`, also ignored by git.
4. `flutter pub get`, then `flutter run -d macos`.

## Code layout

| Path | Role |
|------|------|
| `lib/model/` | The records, `Household` that ties them together, and `QuickEntry` that reads a typed line |
| `lib/data/` | PowerSync schema, `HomeDao`, and Riverpod providers |
| `lib/ui/` | Screens by subject; `home_shell.dart` picks tabs or the three-pane window |
| `lib/agent_api/` | The local HTTP API behind the MCP server |
| `db/` | Postgres schema, migrations and sync rules |

## Tests

```bash
flutter test
flutter test --update-goldens test/readme_screenshot_generator_test.dart  # rewrites screenshots/
```
