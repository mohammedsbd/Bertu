# ADR-002: Riverpod for state

Status: Proposed

## Context
Several screens will show the same data, and tests must run without a phone. The
project also requires Riverpod.

## Options
1. `setState` and InheritedWidget
2. Riverpod
3. BLoC

## Decision
Riverpod, with providers written by hand. State that only one widget needs, such as
the text in a form, can stay in `setState`.

## Consequences
+ A test can replace a provider in one line. See `test/app_test.dart`.
− Everyone must learn when to use `watch` and when to use `read`.
