# API contract for the NestJS server

The app does not use a server yet. This page is a proposal for one, based on the
repository interfaces in
[`repositories.dart`](../packages/stride_domain/lib/src/repositories.dart).

## Rules

- JSON bodies use the same field names as the `toJson` methods in
  `packages/stride_domain`.
- All paths except `/auth/signup` and `/auth/login` need
  `Authorization: Bearer <token>`. The server finds the user from the token, never
  from the request body.
- Days are `YYYY-MM-DD` in the user's own time zone. Moments are ISO 8601 in UTC.
- Errors look like `{ "message": "Plain words for the user" }`.
- Hash passwords with bcrypt or argon2.

## Endpoints

| Method | Path | Body | Answer | Used by |
|---|---|---|---|---|
| POST | `/auth/signup` | `{ name, email, password }` | `{ token, account }`, or 409 if the email is used | `AuthRepository.signUp` |
| POST | `/auth/login` | `{ email, password }` | `{ token, account }`, or 401 | `AuthRepository.logIn` |
| GET | `/me` | | `Account` | `currentAccount` |
| PATCH | `/me` | `{ name }` | `Account` | `rename` |
| DELETE | `/me` | | 204, and removes all the user's data | `deleteAccount` |
| GET | `/me/profile` | | `Profile`, or 404 before onboarding | `ProfileRepository.load` |
| PUT | `/me/profile` | `Profile` | `Profile` | `ProfileRepository.save` |
| GET | `/sessions` | | `WorkoutSession[]` | `SessionRepository.all` |
| PUT | `/sessions/:id` | `WorkoutSession` | `WorkoutSession` | `SessionRepository.save` |
| DELETE | `/sessions/:id` | | 204 | `SessionRepository.delete` |
| GET | `/days` | | `DayLog[]` | `DayLogRepository.all` |
| PUT | `/days/:day` | `DayLog` | `DayLog` | `DayLogRepository.save` |
| POST | `/photos` | multipart file | `{ id }` | `PhotoRepository.save` |
| GET | `/photos/:id` | | image bytes | `PhotoRepository.load` |
| DELETE | `/photos/:id` | | 204 | `PhotoRepository.delete` |
| DELETE | `/photos` | | 204, and removes all the user's photos | `PhotoRepository.deleteAll` |

`PUT` with an id chosen by the app is safe to send twice. That matters when the
network drops and the app tries again.

Workouts ship inside the app (`BundledWorkoutRepository`), so they need no
endpoint.

## Example

`PUT /sessions/1798012800000000`

```json
{
  "id": "1798012800000000",
  "workoutId": "run",
  "workoutName": "Run",
  "startedAt": "2026-12-23T05:30:00.000Z",
  "durationSeconds": 1510,
  "calories": 260,
  "distanceMeters": 4100,
  "setsDone": 0,
  "rating": 3,
  "note": ""
}
```

## Connecting the app

1. `flutter pub add dio flutter_secure_storage`. Keep the token in secure storage.
2. Add the `INTERNET` permission to
   `android/app/src/main/AndroidManifest.xml`. Debug builds already have it.
3. Write `ApiAuthRepository`, `ApiSessionRepository` and so on, next to the local
   ones. Add a timeout to every call and turn network errors into plain words.
4. Change the matching providers: `authRepositoryProvider`,
   `profileRepositoryProvider`, `sessionRepositoryProvider`,
   `dayLogRepositoryProvider` and `photoRepositoryProvider`.
5. Keep the local repositories as a cache, so the app still works offline.
