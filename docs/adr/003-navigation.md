# ADR-003: GoRouter for screens

Status: Proposed

## Context
The app has four main places with a bottom bar. The project requires GoRouter.

## Options
1. `Navigator.push` from each screen
2. GoRouter, with all screens in one list

## Decision
Option 2. Every screen is listed in `lib/app/router.dart`. Each main place is a branch
of a `StatefulShellRoute`, so it keeps its position when you switch.

Use `go` to change place. Use `push` for a screen the user will close.

## Consequences
+ All screens are in one file, and each has its own address on the web.
− Several members will edit `router.dart`, so small merge conflicts can happen there.
