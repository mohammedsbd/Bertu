# ADR-004: go_router with one redirect rule

Status: Accepted

## Context
The user flow has two decisions before the dashboard: is the user logged in, and
is onboarding finished? The project requires go_router.

## Options
1. `Navigator.push` with checks in each screen
2. go_router with one `redirect`

## Decision
Option 2. `AppStage` says where the user is on the way in, and `redirectFor` in
`lib/app/router.dart` turns that into a path. The four main places are branches
of a `StatefulShellRoute`, so each keeps its own position.

We use `go` to change place and after a workout ends, so Back cannot return to a
finished workout. We use `push` for a screen the user will close.

## Consequences
+ Sign-in rules are in one function with its own tests.
+ Every screen has a URL on the web.
− Screens do not navigate after sign-in themselves, which can surprise new
  readers. A comment in the code says so.
