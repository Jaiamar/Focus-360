# FOCUS 360

An Android-first Flutter routine tracker based on `Focus30_App_Development_Documentation.md`, with customizable routines and progress sharing for an exact date range or start date plus duration.

For the complete implementation, data model, algorithms, integrations and build process, see [Technical Architecture and Implementation](TECHNICAL_DOCUMENTATION.md).

## Download for Android

**[Download FOCUS 360 v1.6.2 APK](https://github.com/Jaiamar/Focus-360/releases/download/v1.6.2/Focus-360-v1.6.2.apk)** · [See all releases](https://github.com/Jaiamar/Focus-360/releases)

Open the APK on your Android phone to install it. If Android asks, allow your browser or file manager to install apps. This is a directly distributed APK, not a Play Store release. If Android accepts it as an update, your existing app data is kept.

## Use the app

1. Enter your name and see Amar’s welcome message. Choose a challenge name, start date, and timezone. The challenge has no end date.
2. Keep, edit, or deselect the 16 default habits, or add your own.
3. On **Today**, tap the circle beside any habit to mark it complete without entering a time or count. Completed habits move below unfinished ones. Tap a habit row to enter minutes, counts, times or notes, excuse it, or review a past date.
4. In **Habits**, edit goals, schedules, weekdays and order, or delete a habit and its history. Changes apply today or tomorrow; existing logged goals remain intact unless you deliberately delete a habit.
5. In **Progress**, select a single day, 7/30 days, challenge, or custom range. The page shows completed, missed, pending, upcoming and excused counts, a habit summary, and expandable daily entries. The monthly Daily momentum calendar turns a darker green as more habits are completed each day. Tap any habit in the summary to see a month calendar of its completed, missed, pending, upcoming and unscheduled days. For a single date, use the same From and To date. For a duration, choose the start and enter the number of calendar days. Future dates, including a custom end date, show scheduled habits as Upcoming and do not lower the completion rate.
6. Tap **Share progress** to preview and open the device share sheet. **Save PDF**, **Export CSV**, and **Copy report** include every scheduled habit, its status, goal and recorded value in the selected range. Progress reports exclude private notes, journal content and ratings; the full JSON backup includes those private records.

After setup, a short tour introduces Today, Habits, Focus, Progress, and Settings. Reopen it from Settings at any time. The app asks whether to allow habit notifications. Habit alerts now use a high-importance channel with sound, vibration and heads-up banners; individual alerts and quiet hours are editable in Settings. Use **Send test notification** in Habit notifications to check the phone's behavior. On Android, add multiple installed distraction apps in Settings to see each app's screen time today and optionally receive a separate alert for each after 30 minutes or 1 hour of daily use (default 1 hour). Grant Android Usage Access separately. Android checks about every 15 minutes, so an alert may arrive later than the exact limit. Usage is counted on the device and is not uploaded.

Also included: an editable name in Settings, a recoverable focus timer, reading library with session pages, private reflection drafts and optional ratings, light/dark/system themes, streaks, and validated full JSON backup/restore.
Google sign-in is optional during onboarding and in Settings. It never fills in your app name; enter the name you want. In Settings, **Google Drive sync → Sync now** saves a private copy of your full routine and journal in the signed-in account's hidden app data folder. Run Sync now on each device after changes. If the phone and Drive copies differ, choose which entire copy to keep; this version does not merge changes or sync automatically. Configure the matching Firebase Android app, Google sign-in provider, signing certificate fingerprints, Google Drive API, and `drive.appdata` OAuth scope before building your own APK.
**Reset app** in Settings permanently deletes all local data and settings, cancels reminders, and returns to onboarding after confirmation. Export a full backup first if you want to keep a copy.

## Run and build

Developed with Flutter 3.38.4 / Dart 3.10.3. Keep `pubspec.lock`: newer dependency combinations are not necessarily compatible with this SDK.

```powershell
flutter pub get
flutter run
flutter build apk --release
flutter build appbundle --release
```

To build Google sign-in, download `google-services.json` for your Android app from Firebase and place it in `android/app/`. This project-specific config is kept out of the Git repository. Restrict its Firebase API key to Firebase-related APIs in Google Cloud Console → APIs & Services → Credentials.

Release builds use the upload keystore and `key.properties` in `%USERPROFILE%\Documents\Focus360 Play Signing`. Keep both files private and backed up; they are not committed to Git. The Play bundle is `build/app/outputs/bundle/release/app-release.aab`. The internal application ID remains `dev.focus30.focus30`. Register the Play app-signing certificate fingerprints in Firebase before testing Google sign-in and Drive sync from a Play-installed build. No Play Store upload has been performed.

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

The app has a Flutter presentation layer, an `AppController` for state changes, domain models and report calculations, and a Drift/SQLite repository. Optional integrations include Firebase Auth, manual Google Drive sync, local habit reminders and a Kotlin Android usage monitor. See [Technical Architecture and Implementation](TECHNICAL_DOCUMENTATION.md) for schemas, algorithms and data flows.

Rebuild generated assets when their sources change:

```powershell
dart run build_runner build --force-jit
dart compile js -O2 tool/drift_worker.dart -o web/drift_worker.dart.js
dart run tool/generate_brand_assets.dart
```

`--force-jit` avoids a build_runner AOT/build-hooks incompatibility in this Dart SDK. SQLite WASM matches sqlite3 2.9.4. Drift is pinned to 2.31.0 and image to 4.5.4 for this toolchain. Font license: `assets/fonts/LICENSE.txt`.

## Privacy and release limits

Read the [FOCUS 360 Privacy Policy](https://github.com/Jaiamar/Focus-360/blob/main/PRIVACY_POLICY.md). This public page is also linked from More → Privacy policy in the app.

The core routine remains local and works offline. Google sign-in and manual Google Drive sync are optional. A Drive copy and full JSON backup include private journal content and are **not separately encrypted by this app**; progress reports exclude private notes. Reset clears local data but does not delete a Drive copy or exported files. Android Usage Access and notifications are optional, and usage totals stay on the device.

The older downloadable APK was debug-key signed for direct distribution. Play signing, store acceptance, accessibility and force-stop/reboot notification behavior require further validation. Existing debug-signed installations cannot be updated in place by a Play-signed build; export a full backup before moving to the Play version. Android is the primary tested target; other native platform integrations have not received the same device testing. See [Technical Architecture and Implementation](TECHNICAL_DOCUMENTATION.md#8-security-privacy-and-release-limits) for details.
