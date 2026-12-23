# ADR-002: Riverpod for state management

Status: Accepted

## Context
Finished workouts are used by the dashboard, stats, profile and workout list.
Data loads asynchronously, and we must test without a phone. The project also
requires Riverpod.

## Options
1. `setState` and InheritedWidget
2. Riverpod
3. BLoC

## Decision
Riverpod, with `Notifier`, `AsyncNotifier`, `Provider` and `FutureProvider`. We
write providers by hand, without code generation, because it is easier to read
and explain. `setState` stays for state that one widget owns, such as text in a
form.

## Consequences
+ One line in a test swaps the real storage, clock or GPS for a fake.
+ `AsyncValue` makes us handle loading and error states.
− Everyone must learn when to use watch, read and listen.
