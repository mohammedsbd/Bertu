# ADR-003: Data on the phone first, server later

Status: Accepted

## Context
Workouts happen in places with weak or no network. The NestJS server is not
built yet, but the app has to work and be tested now.

## Options
1. Wait for the server and call it directly from screens
2. `shared_preferences`
3. Hive behind repository interfaces
4. A SQL database such as Drift behind repository interfaces

## Decision
Option 3. Screens only know the interfaces in `stride_domain`. Hive stores text
and photos, and works on Android, iOS and the web without extra setup. Our
queries are small, so we do not need SQL yet.

## Consequences
+ The app works fully offline.
+ To add the server we write new repository classes. No screen changes.
− Accounts only exist on one phone. Passwords are salted and hashed with
  SHA-256, which is weaker than what the server must do (bcrypt or argon2).
− All workouts are loaded into memory. That is fine for years of personal data,
  but not for many users.
