# ADR-005: What we test

Status: Accepted

## Context
We have little time, so tests must catch the mistakes that hurt users most.

## Options
1. Only manual testing on a phone
2. Tests for rules and main journeys, plus manual testing
3. Tests for every widget

## Decision
Option 2.

- Domain package: calories, streaks, step counting, milestones and JSON.
- App logic: accounts, routing, and the workout timer with a fake clock.
- Main journeys through the real screens with in-memory storage.
- The main screens at 360, 700 and 1200 dp and in landscape, with normal and
  200% text. Any overflow fails the test.

## Consequences
+ The whole suite runs in seconds, without a phone.
− GPS, the camera, notifications and the step sensor are faked, so we check them
  by hand on a phone.
