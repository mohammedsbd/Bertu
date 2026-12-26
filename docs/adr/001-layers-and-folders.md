# ADR-001: Folders by feature, rules in their own package

Status: Proposed

## Context
Four people will work on the app at the same time.

## Options
1. One folder per kind of file: `screens/`, `models/`, `services/`
2. One folder per feature

## Decision
Option 2. A feature keeps its screens in `presentation/` and, when it saves or loads
something, that code in `data/`. Rules that need no screen go in
`packages/stride_domain`, which is plain Dart and cannot import Flutter by accident.

## Consequences
+ Each member mostly works in their own folder, so we get fewer merge conflicts.
+ Rules can be tested quickly, without a phone.
− More folders than a small app strictly needs.
