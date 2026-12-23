# ADR-001: Folders by feature, three layers

Status: Accepted

## Context
Several people work on the app at the same time. The data is on the phone now
and will move to a NestJS server later.

## Options
1. One folder per layer: `screens/`, `models/`, `services/`
2. One folder per feature, with layers inside

## Decision
Option 2. Each feature has `presentation/` and, when it needs one, `data/`. The
domain is a separate pure Dart package, `packages/stride_domain`, so it cannot
import Flutter by accident.

## Consequences
+ One person can own one feature folder.
+ The rules (calories, streaks, steps) are tested in milliseconds.
− More files than putting everything in one place.
− Features still use each other. The dashboard, for example, reads workouts.
