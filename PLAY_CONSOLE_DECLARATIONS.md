# FOCUS 360 Play Console preparation

Use this sheet when a Play Console developer account exists. Review every answer against the exact bundle uploaded to Play. Do not submit a guessed Data safety answer.

## App identity and access

- App name: **FOCUS 360**
- Package ID: `dev.focus30.focus30`
- Category: Productivity (suggested)
- Ads: No ads are implemented in the current app.
- App access: Core routine works without sign-in. Give reviewers access to optional Google sign-in and manual Drive sync if those features are in the submitted build.
- Target audience: Choose the intended age group in Play Console. The app is not designed for children; the developer must confirm the age selection.
- Content rating: Complete Play's questionnaire based on the submitted app. The app has user-written private reflections and no published user content.

## Privacy policy and account deletion URLs

- Privacy policy: https://github.com/Jaiamar/Focus-360/blob/main/PRIVACY_POLICY.md
- Account deletion request: https://github.com/Jaiamar/Focus-360/blob/main/ACCOUNT_DELETION.md
- Support email: jaiamarifs@gmail.com
- The current app exposes a Privacy policy entry under More. Confirm the submitted bundle opens the full public policy link.

## Data safety inventory

Google Play defines collection as data transmitted off the device, including SDK transmissions. The optional features below require disclosure even when most routine use is local. Review SDK behavior and the final form's precise categories before submission.

| Data | Trigger and destination | Suggested form treatment |
| --- | --- | --- |
| Google email address and Firebase user ID | Optional Google sign-in; Firebase Authentication / Google | Collected, optional; account management and app functionality. |
| Habits, progress, settings, journal and reflections | User taps Sync now; private Google Drive `appDataFolder` | Collected, optional; app functionality / backup. Classify private journal text under user-generated content as appropriate in the current form. |
| App usage duration for selected distraction apps | Android Usage Access; processed on device | Accessed locally; not uploaded by this feature. Describe it in the privacy policy and permission explanation. |
| Exported PDF, CSV, JSON and share text | User chooses device destination or share target | User-directed export; confirm the chosen destination's behavior. |
| Firebase/Google SDK identifiers and diagnostics | SDK-controlled network requests | Review the current Firebase and Google SDK data disclosures and include any additional collected data types they identify. |

The app uses HTTPS for Google services. Local SQLite and the readable JSON backup are not separately encrypted by FOCUS 360. Reset removes local records; deleting the Firebase Authentication record or Drive copy requires the separate account deletion process. Do not claim that Reset erases cloud or exported copies.

## Play signing and test

1. Upload the current signed AAB to an internal or closed test track.
2. In **Play Console → App integrity**, copy the **app signing certificate** SHA-1 and SHA-256 to Firebase's Android app. The upload certificate is different and does not replace the Play app signing certificate for installed builds.
3. Download the refreshed `google-services.json`, rebuild with a higher version code, upload to Play, and install the build from Play on a test device.
4. Confirm optional Google sign-in, Drive consent, **Sync now**, restore from Drive, sign-out, offline routine use, usage access, notifications and account-deletion contact path.
5. Existing direct APK installs used the debug key. They cannot update in place to a differently signed Play install. Export a full JSON backup before switching installations, then restore it in the Play-installed app.

The Play account, app content forms, Play-signed install and production eligibility must be completed in Play Console. A locally installed APK does not verify Play signing or OAuth fingerprints.
