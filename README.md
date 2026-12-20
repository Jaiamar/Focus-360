# FOCUS 360

An Android-first Flutter routine tracker based on `Focus30_App_Development_Documentation.md`, with customizable routines and progress sharing for an exact date range or start date plus duration.

## Download for Android

**[Download FOCUS 360 v1.6.1 APK](https://github.com/Jaiamar/Focus-360/releases/download/v1.6.1/Focus-360-v1.6.1.apk)** · [See all releases](https://github.com/Jaiamar/Focus-360/releases)

Open the APK on your Android phone to install it. If Android asks, allow your browser or file manager to install apps. This is a directly distributed APK, not a Play Store release. If Android accepts it as an update, your existing app data is kept.

## Use the app

1. Enter your name and see Amar’s welcome message. Choose a challenge name, start date, and timezone. The challenge has no end date.
2. Keep, edit, or deselect the 16 default habits, or add your own.
3. On **Today**, tap the circle beside any habit to mark it complete without entering a time or count. Completed habits move below unfinished ones. Tap a habit row to enter minutes, counts, times or notes, excuse it, or review a past date.
4. In **Habits**, edit goals, schedules, weekdays and order, or delete a habit and its history. Changes apply today or tomorrow; existing logged goals remain intact unless you deliberately delete a habit.
5. In **Progress**, select a single day, 7/30 days, challenge, or custom range. The page shows completed, missed, pending, upcoming and excused counts, a habit summary, and expandable daily entries. The monthly Daily momentum calendar turns a darker green as more habits are completed each day. Tap any habit in the summary to see a month calendar of its completed, missed, pending, upcoming and unscheduled days. For a single date, use the same From and To date. For a duration, choose the start and enter the number of calendar days. Future dates, including a custom end date, show scheduled habits as Upcoming and do not lower the completion rate.
6. Tap **Share progress** to preview and open the device share sheet. **Save PDF**, **Export CSV**, and **Copy report** include every scheduled habit, its status, goal and recorded value in the selected range. Progress reports exclude private notes, journal content and ratings; the full JSON backup includes those private records.

After setup, a short tour introduces Today, Habits, Focus, Progress, and Settings. Reopen it from Settings at any time. The app asks whether to allow habit notifications. If allowed, each selected habit has an alert at its scheduled time; individual alerts and quiet hours are editable in Settings. On Android, add multiple installed distraction apps in Settings to see each app's screen time today and optionally receive a separate alert for each after 30 minutes or 1 hour of daily use (default 1 hour). Grant Android Usage Access separately. Android checks about every 15 minutes, so an alert may arrive later than the exact limit. Usage is counted on the device and is not uploaded.

Also included: an editable name in Settings, a recoverable focus timer, reading library with session pages, private reflection drafts and optional ratings, light/dark/system themes, streaks, and validated full JSON backup/restore.
Google sign-in is optional during onboarding and in Settings. It never fills in your app name; enter the name you want. In Settings, **Google Drive sync → Sync now** saves a private copy of your full routine and journal in the signed-in account's hidden app data folder. Run Sync now on each device after changes. If the phone and Drive copies differ, choose which entire copy to keep; this version does not merge changes or sync automatically. Configure the matching Firebase Android app, Google sign-in provider, signing certificate fingerprints, Google Drive API, and `drive.appdata` OAuth scope before building your own APK.
**Reset app** in Settings permanently deletes all local data and settings, cancels reminders, and returns to onboarding after confirmation. Export a full backup first if you want to keep a copy.

## Run and build

Developed with Flutter 3.38.4 / Dart 3.10.3. Keep `pubspec.lock`: newer dependency combinations are not necessarily compatible with this SDK.

```powershell
flutter pub get
flutter run
flutter build apk --release
```

To build Google sign-in, download `google-services.json` for your Android app from Firebase and place it in `android/app/`. This project-specific config is kept out of the Git repository. Restrict its Firebase API key to Firebase-related APIs in Google Cloud Console → APIs & Services → Credentials.

APK: `build/app/outputs/flutter-apk/app-release.apk`. This is a **development distribution signed with the local debug key**, including the optimized release-mode APK. The internal application ID and database filename still use `focus30` so installing this update keeps existing data. Configure a permanent package ID and secure release signing before Play Store distribution. No Play Store upload has been performed.

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 5300 --bind 127.0.0.1 --directory build/web
```

Open `http://127.0.0.1:5300`. Fonts, rendering resources, SQLite WASM and the database worker are bundled. Web storage is browser/origin-specific; clearing site data deletes it. Native Android is the primary offline target. Background reminders are mobile-only.

## Verify

```powershell
flutter analyze --no-pub
flutter test --no-pub
```

On Windows, native SQLite tests can use an installed SQLite DLL:

```powershell
$env:FOCUS30_SQLITE_LIBRARY = 'C:\Python314\DLLs\sqlite3.dll'
flutter test --no-pub
```

The variable is test-only; the Android app bundles SQLite. Tests cover inclusive dates, fixed timezones, weighted scoring, excuses, historical revisions, timer recovery and duplicate saves, atomic reading updates, failed-restore rollback, backup validation, report privacy, CSV formula protection, quiet hours, mobile navigation, large-text forms, responsive rendering and PDF generation. Rendering tests use isolated fixtures and write screenshots into `build/screenshots/`.

## Architecture

- `lib/domain/`: typed models, calendar rules, status, streaks and reports.
- `lib/data/`: Drift/SQLite schema, incremental transactional persistence and backup validation.
- `lib/app/controller.dart`: serialized state mutations; save failures retain prior state.
- `lib/ui/`: five primary screens and their editors.
- `lib/services/`: user-initiated sharing/export and optional mobile reminders.
- `test/`: domain, repository, widget and rendering checks.
- `tool/`: reproducible icon generation and web database worker source.

SQLite uses separate habit, occurrence, session, book, reflection and settings tables. Primary keys, unique habit/date keys, foreign keys, indexes and transactions protect relationships. Typed entity payloads store occurrence snapshots and metadata; this is a compact schema rather than the specification's fully normalized table-per-concept design. Only changed records are written. A new schema version requires an explicit migration; failures never trigger an automatic wipe.

Rebuild generated assets when their sources change:

```powershell
dart run build_runner build --force-jit
dart compile js -O2 tool/drift_worker.dart -o web/drift_worker.dart.js
dart run tool/generate_brand_assets.dart
```

`--force-jit` avoids a build_runner AOT/build-hooks incompatibility in this Dart SDK. SQLite WASM matches sqlite3 2.9.4. Drift is pinned to 2.31.0 and image to 4.5.4 for this toolchain. Font license: `assets/fonts/LICENSE.txt`.

## Privacy and remaining release work

- No account, backend, analytics, ads or automatic progress uploads. Data is local and **not separately encrypted by the app**. Full JSON backups are readable and explicitly include private reflections.
- Android cloud backup/device transfer of app data is excluded. Debug builds include Flutter's development network permission; verify the final release manifest for distribution.
- Habit notifications are optional, inexact and respect cross-midnight quiet hours. Seven days of alerts are scheduled and refreshed on open/resume. Instagram Usage Access is separate and optional; its background checks run at roughly 15-minute intervals and can be delayed by battery restrictions. Timer state survives restart, but there is no background timer-completion alarm.
- The browser build compiles; live browser inspection was not performed because browser access was declined. Rendering checks exercise Flutter screens without browser network access.
- iOS/Windows project scaffolding is included, but those native builds and OS-specific share/notification flows have not been verified. Physical-device accessibility, force-stop/reboot reminder delivery, five-year performance and signed store release acceptance remain release checks.
- This version uses 24-hour schedules and Monday-first calendars. Per-challenge timezone changes, configurable week start, localization, standalone manual book-session/reread workflows, session date reassignment, focus-rating trend charts and the deferred-final-report grace banner remain follow-up items from the longer specification. Journal ratings are saved and editable but are not medical or productivity scores.
- There is no cloud sync, app lock, widget or automatic app blocking. Native sharing uses the user's installed share targets; the user chooses the recipient.

Official references: [Flutter architecture](https://docs.flutter.dev/app-architecture/guide), [Drift web setup](https://drift.simonbinder.eu/platforms/web/), [share_plus](https://pub.dev/packages/share_plus), [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications), [file_picker](https://pub.dev/packages/file_picker).
