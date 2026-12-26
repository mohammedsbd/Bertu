# Bertu

Bertu will be a simple fitness app for Android, iOS and the web, built with
Flutter. It is at an early stage: only the base is ready.

Bertu (በርቱ) is Amharic for "keep it up", said to a group. The code uses the older
name `stride` in its package name and app id.

Group project for SE331 Mobile Application Development, BITS College.

## Where we are

Done:

- Project structure, theme and logo
- Riverpod for state and GoRouter for navigation
- Four placeholder screens with a bottom bar: Home, Workouts, Stats and Profile

Not built yet:

- Sign up and log in
- Workouts with a timer
- Step counting and GPS tracking
- Stats and history
- Saving data, and the NestJS server

## Run it

You need [Flutter](https://docs.flutter.dev/get-started) 3.50 or newer, and Android
Studio with an emulator, or an Android phone with USB debugging turned on.

```bash
git clone https://github.com/mohammedsbd/FLutter-Fitness-app.git
cd FLutter-Fitness-app
flutter pub get
flutter run
```

`flutter doctor` lists anything that is missing. The first Android build can take
several minutes.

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
  main.dart          starts the app
  app/               router, bottom bar, theme, spacing
  core/              small things that many features use
  features/          one folder per feature, placeholder screens for now
    home/
    workouts/
    stats/
    profile/
packages/
  stride_domain/     rules in plain Dart, without Flutter
test/                app tests
docs/                design files and decisions
```

Start reading at `lib/main.dart`, then `lib/app/router.dart`. The greeting on Home
shows how the parts work together: the rule is in `stride_domain`, the time comes from
a Riverpod provider in `lib/core/clock.dart`, and `home_screen.dart` shows the result.

To add a screen, create it in its feature's `presentation/` folder and list it in
`lib/app/router.dart`.

Import `package:material_ui/material_ui.dart` for widgets, not
`package:flutter/material.dart`. Flutter moved Material into its own package. The
widgets are the same.

Why we chose this: [folders](docs/adr/001-layers-and-folders.md),
[Riverpod](docs/adr/002-state-management.md) and
[GoRouter](docs/adr/003-navigation.md).

## Work on a task

The tasks are in the
[project task list](https://github.com/mohammedsbd/FLutter-Fitness-app/issues/23).
Make a branch from `main` for your task, then open a pull request. Another member
reviews it before it is merged.

## Design

- [Sitemap](docs/design/sitemap.jpg)
- [User flow](docs/design/userflow.jpg)
- [Wireframes](docs/design/wireframe.pdf)
- [Interview questions](docs/design/interview-questions.pdf)
- [Plan for the server](docs/api-contract.md)

## Use of AI

As the course policy asks, we disclose that this project is built with help from
Claude Code (Anthropic). Each team member must be able to explain the code they
present.
