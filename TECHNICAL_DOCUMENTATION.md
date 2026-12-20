# FOCUS 360: Technical Architecture and Implementation

This document describes the implementation in version **1.6.2+15**. The application is an Android-first Flutter routine tracker. Its primary data store is local SQLite. Google sign-in and user-initiated Google Drive sync are optional. The Android application ID is `dev.focus30.focus30` for compatibility with earlier installations, although the product name is FOCUS 360.

## 1. Scope and behavior

FOCUS 360 lets a user define an ongoing challenge, customize scheduled habits, record completion, run focus sessions, track reading and reflections, review progress by date, and export reports. Habits support five goal types: checkbox, avoidance confirmation, duration, count, and time of day. Any scheduled habit can also be marked complete with a single tick.

The app works without an account or network connection. Google login does not choose the user's display name; onboarding asks for it separately. Drive sync is explicit: the user presses **Sync now** on each device. If local and remote copies differ, the app asks which complete copy to retain. It does not merge records or sync automatically.

## 2. System architecture

```mermaid
flowchart TD
  UI[Flutter screens and editors] --> Controller[AppController]
  UI --> Reports[ProgressReport and calendar rules]
  Controller --> Model[AppData and typed domain entities]
  Controller --> DB[Drift repository]
  DB --> SQLite[(Local SQLite database)]
  UI --> Export[PDF, CSV, text and JSON exports]
  UI --> Auth[Firebase Auth and Google Sign-In]
  Auth --> Drive[Drive sync service]
  Drive --> AppFolder[(Google Drive appDataFolder)]
  UI --> Reminders[Local notification service]
  UI --> Channel[Flutter method channel]
  Channel --> Android[Android usage monitor and WorkManager]
```

| Layer | Main files | Responsibility |
| --- | --- | --- |
| Entry and navigation | `lib/main.dart` | Local bootstrap, optional background Google initialization, Riverpod controller injection, `go_router` navigation, startup permission gates. |
| Presentation | `lib/ui/` | Onboarding, first-use tour, Today, Habits, Focus, Progress, More, editors, calendar and theme. |
| Application state | `lib/app/controller.dart` | Validated state changes, timers, check-ins, habit changes, backup replacement and reset. |
| Domain | `lib/domain/models.dart`, `lib/domain/reports.dart` | Date and scheduling rules, habit evaluation, status, streaks and report aggregation. |
| Persistence | `lib/data/database.dart`, `lib/data/backup.dart` | Drift schema, transactional SQLite writes, JSON backup import and validation. `database.g.dart` is generated. |
| Integrations | `lib/services/` | File exports, local reminders, Google account authorization, Drive REST access and Android usage channel. |
| Android platform | `android/app/src/main/kotlin/dev/focus30/focus30/` | Installed-app discovery, Usage Access checks, foreground-time calculation and scheduled usage alerts. |

`AppController` is exposed through a Riverpod provider and notifies the UI after a successful save. `go_router` selects one of the five primary sections. Firebase initialization starts after local data has loaded and the app has rendered, so Google services do not hold up the offline routine.

## 3. Data model and persistence

`AppData` contains the current list of habits, scheduled occurrences, focus sessions, books, reflections and challenges, plus timer and preference state. A `Challenge` has a start date and remains open until archived; it has no mandatory end date.

| Entity | Relevant fields | Purpose |
| --- | --- | --- |
| `Habit` | ID, name, type, target, scheduled minute, weekdays, `from`, optional `until`, order | Current habit definition and schedule. |
| `Occurrence` | ID, date, **snapshot of Habit**, optional value/result/manual seconds/note | A scheduled habit on one calendar date, including its historical goal. |
| `FocusSession` | ID, date, mode, seconds, optional occurrence and book references, pages | Completed focus or reading activity. |
| `TimerState` | Target, elapsed seconds, wall-clock anchor, review flag | Recoverable in-progress timer. |
| `Book` | Reading metadata, current page, optional total | Reading library and progress. |
| `Reflection` | Date, text, saved state and rating | Private journal content. |
| `Challenge` | ID, name, start, archive state | Ongoing routine period. |

Dates are stored as `YYYY-MM-DD` calendar keys. The chosen IANA timezone determines “today”; UTC calendar arithmetic (`parseDay`, `shiftDay`, `daysBetween`) avoids elapsed-hour errors across daylight-saving changes. Habit schedules use inclusive `from`, exclusive `until`, and ISO weekdays 1–7. An occurrence stores a copy of the habit definition, so edits to a future target do not retroactively change recorded historical goals.

Drift stores habits, occurrences, sessions, books, reflections and settings in separate SQLite tables. IDs are primary keys, `(habitId, day)` is unique for occurrences, and session references use foreign keys. Day indexes support range queries. Entity payloads are JSON inside these tables; this is a compact relational schema, not a fully normalized column for every field. The database is currently schema version 1. `AppDatabase.save` compares previous and next payloads, writes changed rows, removes deleted rows in dependency order, and commits in one transaction. A failed transaction leaves the previous persisted state intact. Schema changes require an explicit migration; the app does not wipe the database when it cannot open it.

The native database file retains the internal name `focus30` to preserve existing installations. Android OS cloud backup and device transfer of this database are disabled; Google Drive sync is a separate user action.

## 4. Core algorithms

### 4.1 Scheduling and historical revisions

For each calendar day in the requested horizon, the generator checks each habit's date bounds and weekday set. It creates an occurrence only if the `(habit ID, date)` key is not already present. The controller normally maintains a rolling horizon through today plus 30 days and refreshes it after date changes or app resume. Habit edits can take effect today or tomorrow. Unlogged future occurrences are regenerated with revised definitions; logged records and their goal snapshots are retained. Archiving stops future scheduling while preserving past credit. Explicit deletion removes the habit and linked occurrence/session history.

### 4.2 Completion and status

A manual `met` result makes any habit complete; `excused` and `unmet` override numeric progress. Without a manual tick, duration compares accumulated manual plus linked session seconds against `target × 60`; count compares its value with the target; time checks whether the recorded minute is at or before the target. Checkbox and avoidance habits need an explicit confirmation. Future dates are `Upcoming`; past scheduled but incomplete dates are `Missed` in reports; today may be `Pending`. Excused entries are excluded from the completion denominator. The Today UI moves completed habits below open habits without changing their stored order.

### 4.3 Progress and calendars

`ProgressReport(start, end)` uses inclusive calendar bounds. It takes persisted occurrences in that range and synthesizes scheduled **future** occurrences for preview without writing them to SQLite. Completion rate is:

```text
completed eligible habit-days / eligible habit-days
eligible = scheduled dates through today, excluding excused entries
```

When there are no eligible entries, the report shows `N/A`. The report aggregates by date and by habit, with completed, missed, pending, upcoming and excused counts. The Day by day UI displays only dates with scheduled items; after a reset and new challenge, earlier empty dates no longer appear as `0/0` history. Custom ranges can include future dates without reducing the completion rate.

The monthly momentum calendar calculates `completed / eligible` for each day and interpolates from pale green to dark green. Zero-completion or zero-eligible days are gray. The per-habit calendar instead maps status to green, red, amber, blue or gray. Streak calculation walks chronological scheduled occurrences, increments on completion, resets on a missed past occurrence, and does not treat an unfinished current day as a broken streak.

### 4.4 Focus timer and reading consistency

The timer stores accumulated elapsed seconds and an optional wall-clock anchor. While running, elapsed time is computed from the saved value plus `now - anchor`; pausing freezes that value. Completing a timer enters a review state before a session is saved. The session ID equals the timer ID, and the controller checks for an existing session before accepting it, preventing duplicate saves. Recording pages updates the linked book in the same state transaction. Deleting a linked session reverses its page contribution.

### 4.5 Habit reminders

The Flutter notification service selects incomplete, non-excused occurrences for the next seven days. It removes entries in the user's quiet-hours interval, including intervals crossing midnight, converts scheduled local times with the selected timezone, cancels stale pending notifications and schedules the new set. Android uses a high-importance notification channel with default sound, vibration and heads-up presentation. A new channel ID replaces the old silent channel because Android does not allow an app to raise an existing channel's importance. Settings includes an immediate test notification. Scheduling remains inexact and the app refreshes on open or resume; sound and banners still depend on the user's channel, Do Not Disturb and device settings.

### 4.6 Distraction-app usage

Android lists launchable installed apps through a method channel. The user can select multiple package names. Usage Access is granted in Android Settings, separate from notification permission. For each selected app, `UsageStatsManager.queryEvents` is scanned from before local midnight through the current time. Foreground/background transitions accumulate foreground milliseconds, clipped to today's midnight, then convert to whole minutes. A WorkManager job checks roughly every 15 minutes. When an enabled app crosses the shared 30- or 60-minute daily threshold, it emits one notification for that package and day. Android may delay the check. Usage totals are calculated on device and are not uploaded to Drive.

### 4.7 Reports, backups and reset

The selected date range is the single source for text, CSV and PDF progress exports. CSV cells are quoted and spreadsheet-formula prefixes are escaped. Shared progress reports include statuses, goals and recorded values but exclude private journal text and notes. A full JSON backup is different: it includes private content. Import validates format/schema, size, IDs, relationships and domain constraints before replacing local data. Reset creates a fresh `AppData`, removes persisted local records in one database transaction, cancels habit reminders and disables periodic usage checks. It does **not** delete a previously uploaded Drive copy or exported files.

## 5. Google account and Drive data flow

Firebase Auth establishes the Google identity; onboarding still requests an independent app name. Drive access uses an additional OAuth grant for `https://www.googleapis.com/auth/drive.appdata`. The app checks that the Google account supplying the Drive token matches the Firebase Google provider identity.

On **Sync now**, the service lists a file named `focus360-sync.json` in the account's private Drive `appDataFolder`. It downloads and validates an existing backup, or creates one with a resumable upload if none exists. If the phone and Drive payloads are equal, no replacement is needed. If they differ, the user chooses **Use this phone**, **Use Drive copy**, or **Cancel**. Choosing Drive validates and transactionally replaces the local data, while keeping this device's notification, Usage Access and tour prompt flags. The sync is whole-copy and manual; there is no automatic background upload, field-level merge or conflict-free multi-device editing. The backup is readable JSON inside the user's Drive account and is not separately encrypted by the app. An active focus timer must be finished or discarded before sync.

The Android Firebase config belongs in `android/app/google-services.json` and is ignored by Git in the current tree. The Firebase API key is an app identifier, not a substitute for authorization; keep it restricted to Firebase-related APIs. Google Drive uses OAuth, not that API key. No Gemini Developer API key is included in the app.

## 6. Toolchain and dependencies

| Component | Current role |
| --- | --- |
| Flutter 3.38.4 / Dart 3.10.3 | Cross-platform UI, application logic, rendering and test framework. |
| Riverpod | Controller dependency injection. |
| go_router | Five-section navigation. |
| Drift 2.31.0, SQLite, sqlite3 | Typed local database, generated queries and transactional persistence. |
| Kotlin 2.4.10, Android Gradle Plugin 8.12.1, Java 17 | Android host build and platform code. |
| Android WorkManager 2.12.0 | Periodic distraction usage checks. |
| Firebase Core/Auth, google_sign_in | Optional Google identity and Drive authorization. |
| Google Drive REST API, `http` | Explicit app-data backup upload/download. |
| flutter_local_notifications, timezone | Scheduled habit alerts in the selected timezone. |
| pdf, file_picker, share_plus | PDF/CSV/JSON saving and Android sharing. |
| flutter_test, flutter_lints, build_runner | Automated checks, static analysis and Drift generation. |
| Android SDK and `adb` | Release APK builds, USB installation and physical-device verification. |
| Git and GitHub | Version control, source distribution and downloadable APK releases. |

`pubspec.lock` pins the resolved Dart packages. The release APK uses the existing local **debug signing key** for direct distribution; it is not a Play Store signing setup. The package ID and database filename still contain `focus30` to retain upgrade compatibility.

## 7. Development, build and verification

1. Install the Flutter/Dart SDK and Android SDK compatible with the versions above.
2. In the Firebase project, register Android package `dev.focus30.focus30`, add the signing certificate fingerprints and enable Google sign-in. Enable Google Drive API and configure the `drive.appdata` consent scope.
3. Download the matching Firebase `google-services.json` into `android/app/`. This local file is required by the Google Services Gradle plugin and is not tracked in the current Git tree.
4. From the repository root, run:

```powershell
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --no-pub
```

The resulting file is `build/app/outputs/flutter-apk/app-release.apk`. Install on a connected development phone with `adb install -r build/app/outputs/flutter-apk/app-release.apk`. To regenerate Drift output after schema changes, run `dart run build_runner build --force-jit` and review the generated migration implications before releasing.

Tests in `test/` cover domain date math, scheduling and completion, backup validation, SQLite mutation/reset behavior, widget flows, large-text layout, calendar readability and PDF generation. These tests do not simulate Google OAuth consent, Drive network availability, Android Usage Access or OS notification delivery. Those paths require physical-device checks.

## 8. Security, privacy and release limits

- Local records are not separately encrypted by FOCUS 360. The JSON backup and Drive copy contain private journal content; progress exports intentionally omit it.
- Google sign-in is optional. Sign-out keeps local data. Reset removes local data but leaves the Drive copy until the user explicitly replaces it through sync or removes it from the Google account.
- Usage Access and notifications are optional Android permissions. Screen-time counts stay on device and are not included in the Drive snapshot.
- Drive sync is manual and replaces an entire copy after a visible choice. Concurrent edits on two devices require the user to choose which copy wins.
- An older Git commit included the Firebase configuration file. It is absent from the current tracked tree, but historical commits and distributed APKs still contain the Firebase client key. Keep that key restricted to the Firebase APIs required by the app; it is not a server credential.
- Current APKs are development distributions signed with a debug key. Before Play Store release, configure durable release signing, complete device and permission tests, review data-safety disclosures and verify package/version migration.
- Android is the primary verified target. The repository includes other platform scaffolding, but platform-specific behavior has not received equivalent device verification.

## 9. Source map

- `lib/main.dart` — startup, navigation, permission gates and platform scheduling triggers.
- `lib/domain/models.dart` — entities, calendar helpers, completion and scheduling.
- `lib/domain/reports.dart` — report aggregation, text/CSV serialization and streaks.
- `lib/data/database.dart` and `lib/data/backup.dart` — persistence and validated backup format.
- `lib/app/controller.dart` — all routine state transitions.
- `lib/services/drive_sync.dart` and `lib/services/google_account.dart` — account and Drive protocol.
- `lib/services/reminders.dart` and `android/app/src/main/kotlin/dev/focus30/focus30/InstagramUsageMonitor.kt` — reminders and usage alerts.
- `lib/services/exports.dart` and `lib/ui/contribution_calendar.dart` — report files and calendar visualization.
- `test/` — domain, persistence, widget and rendering verification.
