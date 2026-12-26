# Bertu

Bertu will be a simple fitness app for Android, iOS and the web, built with
Flutter. This branch is the starting point: one screen with the logo.

Bertu (በርቱ) is Amharic for "keep it up", said to a group. The code uses the older
name `stride` in its package name and app id.

Group project for SE331 Mobile Application Development, BITS College.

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
```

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
