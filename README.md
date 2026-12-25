# Bertu

Bertu is a simple fitness tracker for Android, iOS and the web, built with
Flutter. You set a goal, follow a workout set by set or track a walk with GPS, and
see your day and your trends. It works offline.

Bertu (በርቱ) is Amharic for "keep it up", said to a group. The logo shows someone
saying it. The app was first called Stride, so the code still uses `stride`
in its package names and app id.

Group project for SE331 Mobile Application Development, BITS College.

| Dashboard | Workouts | Live tracker | Stats |
|---|---|---|---|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Workouts](docs/screenshots/workouts.png) | ![Tracker](docs/screenshots/tracker.png) | ![Stats](docs/screenshots/stats.png) |

| Quick add | Milestone | Profile | Dark theme |
|---|---|---|---|
| ![Quick add](docs/screenshots/quick-add.png) | ![Milestone](docs/screenshots/milestone.png) | ![Profile](docs/screenshots/profile.png) | ![Dark](docs/screenshots/dark.png) |

The screenshots use made-up data.

## What it does

- **Start:** create an account or continue without one, then set your body details,
  goal and permissions. Every permission is optional.
- **Dashboard:** active minutes, steps, calories, distance, streak, water and your
  next workout, for any day of this week.
- **Workouts:** search and filter, read the exercises, then follow a timer with sets
  and rests. Walks, runs and rides measure distance with GPS.
- **Quick add:** the + button saves a photo, water, weight, steps or a note.
- **Stats:** active minutes by week, month or year, weight, past workouts and
  milestones.
- **Profile:** personal info, goals, permissions, light or dark theme and a daily
  reminder.

The screens follow our [wireframe](docs/design/wireframe.pdf),
[user flow](docs/design/userflow.jpg) and the answers to our
[interview questions](docs/design/interview-questions.pdf).

## Branches

| Branch | Content |
|---|---|
| `main` | The complete app |
| `progress` | A basic version: account, goal, home screen and workout list. No timer, stats or profile |

## Install and run

You need:

- [Flutter](https://docs.flutter.dev/get-started) 3.50 or newer. Check with
  `flutter --version`.
- Android Studio with the Android SDK, and an emulator or an Android phone with
  USB debugging turned on.

Then:

```bash
git clone https://github.com/mohammedsbd/FLutter-Fitness-app.git
cd FLutter-Fitness-app
flutter pub get
flutter run
```

`flutter doctor` lists anything that is missing. The first Android build downloads
its tools and can take several minutes. To try it in a browser, use
`flutter run -d chrome`. Browsers have no step counter or reminders.

To make an app file you can install on a phone:

```bash
flutter build apk --release
```

The file is `build/app/outputs/flutter-apk/app-release.apk`. It is signed with
Flutter's debug key, which is fine for testing but not for the Play Store.

### If something goes wrong

| Problem | Try |
|---|---|
| "requires compileSdk 37" or a missing SDK platform | Install Android SDK Platform 37 in Android Studio, under SDK Manager |
| "No supported devices connected" | Start an emulator, or allow USB debugging on the phone |
| Strange build errors after switching branches | `flutter clean`, then `flutter pub get` |
| Steps stay at 0 | Emulators have no step sensor. Use a real phone, or add steps with the + button |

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
  core/              storage, permissions, reminders, clock and shared widgets
  features/
    auth/            accounts: sign up, log in, guest
    onboarding/      splash, intro and the three setup steps
    dashboard/       today's rings, water, photos, step counter
    workouts/        list, detail, live tracker, summary
    quick_add/       the sheet behind the + button
    stats/           charts, history, milestones
    profile/         personal info, goals, devices, preferences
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
| `flutter_local_notifications` | The daily reminder |
| `image_picker` | Photos |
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

## The server

The app saves everything on the phone for now. Our NestJS server comes later, and
[docs/api-contract.md](docs/api-contract.md) describes the endpoints it needs. To
connect it, write a class that implements an interface from
`packages/stride_domain/lib/src/repositories.dart`, and return it from that
repository's provider. The screens stay the same.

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
