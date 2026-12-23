# Stride

Stride is a simple fitness tracker for Android, iOS and the web, built with
Flutter. You set a goal, follow a workout set by set or track a walk with GPS, and
see how your day is going. It works offline.

Group project for SE331 Mobile Application Development, BITS College.

| Goal | Dashboard | Workouts | Live tracker | Summary |
|---|---|---|---|---|
| ![Goal](docs/screenshots/goal.png) | ![Dashboard](docs/screenshots/dashboard.png) | ![Workouts](docs/screenshots/workouts.png) | ![Tracker](docs/screenshots/tracker.png) | ![Summary](docs/screenshots/summary.png) |

## Progress

The screens follow our [wireframe](docs/design/wireframe.pdf) and
[user flow](docs/design/userflow.jpg).

| Screens | Status |
|---|---|
| Splash, intro, sign up, log in, about you, goal, permissions | Done |
| Dashboard | Done |
| Workout list, detail, live tracker, summary | Done |
| Stats, history, milestones | Next |
| Quick add with camera | Next |
| Profile, goals, devices, preferences | Next |
| NestJS server | Later |

## Install and run

You need:

- [Flutter](https://docs.flutter.dev/get-started) 3.50 or newer. Check with
  `flutter --version`.
- Android Studio with the Android SDK, and an emulator or an Android phone with
  USB debugging turned on.

Then:

```bash
git clone <repository-url>
cd stride
flutter pub get
flutter run
```

`flutter doctor` lists anything that is missing. The first Android build downloads
its tools and can take several minutes. To try it in a browser, use
`flutter run -d chrome`. Browsers have no step counter or reminders.

The iOS folder is set up, but we have not tested it, because that needs a Mac.

## Check your code

```bash
dart format .
flutter analyze
flutter test
(cd packages/stride_domain && dart test)
```

## How the code is organised

```
lib/
  main.dart          opens storage and starts the app
  app/               router, theme, spacing, app shell
  core/              storage, permissions, clock and shared widgets
  features/
    auth/            accounts: sign up, log in, guest
    onboarding/      splash, intro and the three setup steps
    dashboard/       today's rings, water, week chart, step counter
    workouts/        list, detail, live tracker, summary
    profile/         body details and targets
packages/
  stride_domain/     entities, rules and repository interfaces in pure Dart
test/                app tests
docs/                design files and decisions
```

A feature has up to two layers, and both depend only on the domain:

```
presentation  (screens, notifiers)  ->  stride_domain  <-  data  (repositories)
```

- **Screens** draw state and call methods. They contain no rules.
- **Notifiers** (Riverpod) hold state and use the repositories.
- **Repositories** save and load. Each is created in one provider, so moving from
  the phone to a server changes that line and not the screens.

A good place to start reading is `lib/app/router.dart`. After that, follow one
workout: `workout_detail_screen.dart`, `active_session_notifier.dart`,
`tracker_screen.dart`.

### Main packages

| Package | Used for |
|---|---|
| `go_router` | Screens, tabs and sign-in rules |
| `flutter_riverpod` | Shared state and swapping real parts for fakes in tests |
| `hive_ce_flutter` | Saving data on the phone |
| `geolocator` | Distance on outdoor workouts |
| `pedometer` | Steps |
| `permission_handler` | Asking for permissions |
| `fl_chart` | Charts |

Our code imports `package:material_ui/material_ui.dart`, not
`package:flutter/material.dart` as in the lecture notes. Flutter moved Material
into its own package and marked the old import as deprecated. The widgets are the
same.

## Decisions

Each important choice has a one-page record with the options we compared:

1. [Layers and folders](docs/adr/001-layers-and-folders.md)
2. [State management](docs/adr/002-state-management.md)
3. [Local data first](docs/adr/003-local-data-first.md)
4. [Navigation](docs/adr/004-navigation.md)
5. [Testing](docs/adr/005-testing.md)

## Known limits

- An account exists on one phone only until there is a server.
- If the phone closes the app during a workout, that workout is lost.
- Calories are estimates based on weight, time and type of activity.
- Steps are counted from the first time you allow the step counter.

## Use of AI

As the course policy asks, we disclose that this app was built with help from
Claude Code (Anthropic). It wrote code, tests and documentation from our interview
questions, user flow, sitemap and wireframe. Each team member must be able to
explain the code they present.
