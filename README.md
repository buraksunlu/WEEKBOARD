<p align="center">
  <img src="docs/screenshots/icon.png" width="128" alt="Weekboard icon">
</p>

<h1 align="center">Weekboard</h1>

<p align="center">
  See your week and your projects in a single table.<br>
  A dark, minimal, table-style weekly planner and desktop widget for macOS.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14%2B-15100C?style=flat-square" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-5-E0662A?style=flat-square" alt="Swift 5">
  <img src="https://img.shields.io/badge/SwiftUI-WidgetKit-C9A96E?style=flat-square" alt="SwiftUI + WidgetKit">
  <img src="https://img.shields.io/badge/license-MIT-7D8A5A?style=flat-square" alt="MIT license">
</p>

![Weekboard main window](docs/screenshots/week.png)

## Features

- **Your week as a table.** Days are columns and tasks are rows. Rows stay aligned across all seven days, and today's column is highlighted in orange.
- **Month overview.** Switch to `MONTH` to see the whole month as a calendar, with each day's tasks in their project colors. Click a day to open its week.
- **Put projects on days.** Click the `+` in any day to see your projects and recent tasks, then add one with a single click.
- **Add to a date range.** Use `+ ADD` (⌘N) to place a project or task on many days at once. Pick a shortcut such as "this week", "2 weeks" or "next month", or set two dates. Turn individual weekdays (Mon…Sun) on or off. The sheet shows how many days will be filled before you confirm.
- **Series.** Everything added to a range becomes one series. Remove it in one go with right-click → **Delete series from this day on**.
- **Spread.** Right-click an existing task to copy it to the rest of the week or the next month: every day, weekdays only, or once a week.
- **Drag and drop.** Drag a task onto another day to move it.
- **Desktop widget.** The same table, smaller, and you can tick tasks off right from the widget. The medium size shows 3 days, large shows 4, and extra large shows the whole week.
- **English or Turkish.** Pick the language from the **Language** menu. Texts, weekday and month names and date formats switch at once, in the app and the widget.
- **Local and private.** There is no account, no server and no network access. Your plan lives in a single JSON file on your Mac.

<table>
  <tr>
    <td><img src="docs/screenshots/add-to-dates.png" alt="Add to a date range"></td>
    <td><img src="docs/screenshots/quick-pick.png" alt="Quick pick in a day cell" width="260"></td>
  </tr>
  <tr>
    <td align="center"><b>+ ADD</b>: place a project on every chosen day in a range</td>
    <td align="center"><b>+</b>: pick from your projects or recent tasks</td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/widget-large.png" width="300" alt="Large widget">
  <img src="docs/screenshots/widget-extra-large.png" width="560" alt="Extra large widget">
</p>

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| ⌘N | Add to a date range |
| ⌘1 / ⌘2 | Week / month view |
| ⌘← / ⌘→ | Previous / next week (or month) |
| ⌘T | Jump back to today |

## Installation

You need macOS 14 or later, Xcode 15 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
git clone https://github.com/buraksunlu/weekboard.git
cd weekboard
./install.sh
```

`install.sh` does four things: it generates the Xcode project from `project.yml`, builds the app, copies it to `/Applications` and opens it. After changing the code, run it again to try the latest version.

To add the widget, right-click the desktop, choose **Edit Widgets** and then **Weekboard**.

To work in Xcode instead:

```bash
xcodegen generate
open Weekboard.xcodeproj
```

## Tests

```bash
xcodegen generate
xcodebuild test -project Weekboard.xcodeproj -scheme Weekboard \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO
```

## Project structure

```
App/        App screens: week table, day column, task row, editor,
            quick pick list, add-to-range sheet
Widget/     Desktop widget (WidgetKit)
Shared/     Everything the app and widget share: data model, storage, date helpers,
            spread and range logic, theme colors
Tests/      Unit tests (XCTest)
project.yml XcodeGen project definition
install.sh  Build, install and open
```

The plan is stored as `plan.json` in `~/Library/Application Support/Weekboard/`. Both the app and the widget are sandboxed, and each has an entitlement that allows access to this one folder. This works without an Apple developer account: macOS only shares App Group folders between apps signed by a real developer team. Days are stored as `yyyy-MM-dd` strings instead of dates, so a task never moves to another day when the time zone changes.

## License

[MIT](LICENSE)
