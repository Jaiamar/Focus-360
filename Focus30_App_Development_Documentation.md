# FOCUS30 — Mobile App Development Specification

> **Build better habits. Train your attention. Show up every day.**

| Document field | Details |
|---|---|
| Working product name | FOCUS30 (placeholder; not a verified brand or trademark) |
| Document type | Product requirements, UI/UX design system, software architecture and implementation specification |
| Version | 1.0 |
| Date | 11 December 2026 |
| Platform | Android first; iOS-ready Flutter architecture |
| Product model | Personal, offline-first, privacy-focused habit and routine tracker |
| Initial scope | 30-day challenge, daily routines, timers, reading, progress, journal, reminders, local backup |
| Design direction | Minimal, elegant, calm, premium and intentionally low-distraction |

This is a build specification, not an implemented application. The selected name, visual theme, stack and optional features are proposed defaults; the original routine remains the foundation. All dates and times are editable. No claim is made that the app measures dopamine, neurological change or actual concentration objectively.

---

## 1. Product vision

FOCUS30 helps a user follow a structured daily routine, reduce unnecessary digital distractions, practise focused learning, read books regularly and review progress over a 30-day period. Unlike a social or entertainment app, it should encourage the user to check in quickly and return to real-life activities.

### 1.1 Core problems

- Daily routines are difficult to remember and maintain consistently.
- Generic to-do apps do not distinguish timed habits, avoidance habits, daily measurements and scheduled routines.
- Users need meaningful feedback without guilt, manipulative streak mechanics or unrealistic wellness claims.
- A personal tracker should work without an account, internet connection or recurring hosting expenses.

### 1.2 Product principles

1. **Action first:** open the app, see the next task, record progress, close the app.
2. **Quiet design:** no infinite feeds, ads, social rankings, random rewards or unnecessary animations.
3. **Consistency over perfection:** missed habits do not restart the challenge.
4. **Privacy by default:** routine, journal and wellbeing data stay on the device unless the user exports them.
5. **User control:** edit habits, goals, schedules and reminders at any time; changes must not silently rewrite history.
6. **Honest insights:** display self-reported focus and observed study time, not invented brain scores.

### 1.3 Target audience

Primary: students and young adults who want a structured focus and learning routine. Secondary: anyone who wants an offline habit tracker with a fixed-duration personal challenge.

### 1.4 Success criteria

- User starts the first challenge in under 2 minutes in usability testing.
- A habit can be checked or updated in at most two taps from Today.
- Daily tracking works in airplane mode.
- Timer state survives process death and screen lock.
- Data remains consistent across local midnight, travel, and app updates.
- Users can inspect actual logged minutes, completion rates and self-rated focus without overstated claims.

---

## 2. Scope and feature priorities

| Module | Priority | MVP behavior |
|---|---|---|
| Onboarding | P0 | Start date, duration, timezone, habit template and editable schedule |
| Today dashboard | P0 | Current date, next task, quick check-in, progress, routine timeline |
| Habits | P0 | Create, edit, archive, reorder, schedule and track |
| Challenge | P0 | Day 1–30, calendar, day review and final report |
| Focus timer | P0 | Skill, deep work, meditation, reading and custom duration sessions |
| Progress | P0 | Completion trends, per-habit rates, logged minutes and streaks |
| Reading | P0 | Book list, reading timer, pages and reading history |
| Daily reflection | P0 | Journal, optional focus/energy/sleep ratings and tomorrow's intention |
| Local reminders | P0 | Optional time-based reminders, quiet hours, permission fallback |
| Settings | P0 | Theme, routine settings, time format, timezone and data controls |
| Backup and restore | P0 | Versioned local JSON export/import; readable CSV export |
| Home-screen widget | P1 | Today progress and next habit |
| PDF report | P1 | Share a summary without private notes by default |
| Custom challenge templates | P1 | Reusable routines and 7/30/60/90-day challenge options |
| Optional app lock | P1 | Local device authentication; no claim of database encryption |
| Cloud sync / sign-in | P2 | Separate opt-in future architecture; not needed for MVP |
| Wearable / health integration | P2 | Explicit consent, platform compliance and separate design review |

**Out of scope for MVP:** social feed, friend leaderboard, AI coaching, automatic social-media blocking, device-wide screen-time surveillance, subscriptions, calorie counting, medical diagnosis, clinical concentration assessments and compulsory login.

---

## 3. Default 30-day routine

Seed the following **16 editable habits** once. Start with these defaults, but allow customization before challenge creation. Avoidance habits use explicit evening confirmation; they must not be automatically completed by the clock or by absence of usage data.

| Stable seed key | Habit | Type | Default goal | Suggested time |
|---|---|---|---|---|
| wake | Wake up early | Time (at or before) | 05:30 | 05:30 |
| sleep | Sleep | Duration | 480 min target | Morning check-in |
| sugar | No added sugar | Avoidance | Daily confirmation | 20:25 |
| morning_phone | Phone-free first hour | Avoidance / duration confirmation | 60 min after waking | After first hour |
| social | No social media / reels / shorts | Avoidance | Daily confirmation | 20:25 |
| shower | Cold or cool shower | Checkbox | Once | 06:30 |
| exercise | Workout or active recovery | Duration or checkbox (user selects) | 30 min default; recovery allowed | 06:00 |
| junk | No junk / fried food | Avoidance | Daily confirmation | 20:25 |
| skill | One skill hour | Duration | 60 min | 06:45 |
| meditate | Meditation | Duration | 20 min | 05:40 |
| read | Book reading | Duration | 30 min | 19:45 |
| deep_work | Deep work | Duration | 60 min | 18:00 |
| sunlight | Morning sunlight | Duration | 15 min | After sunrise; manually set |
| quiet | Silence / boredom practice | Duration | 10 min | 20:15 |
| journal | Daily journaling | Checkbox | One saved reflection or explicit completion | 20:25 |
| night_phone | Phone-free before sleep | Avoidance / duration confirmation | 60 min before sleep | Confirm next morning for previous day |

Notes:
- Sleep is a duration target, not a medical prescription. Record sleep ending on the selected local date; an evening plan may target 21:30 bedtime for a 05:30 wake-up. Sleep of 7–9 hours can be acknowledged as a healthy-range option without overriding the user's goal.
- A cold shower is optional and may be replaced with a comfortable shower. The app should not penalize a health-related skip. No unsafe cold-exposure timers or instructions.
- Added sugar does not mean whole fruit or all carbohydrates. Do not use restrictive food language, calorie scoring or shame.
- Active recovery, walking and stretching can count towards movement. Allow rest or an excused skip when ill or injured.
- Morning sunlight is an outdoor-time habit, not direct sun-gazing.
- Some habits overlap in time; skill and deep work minutes are separate by default. Assign a session to one habit unless the user explicitly logs another activity separately.
- A 90-minute focus block is not required. Suggest flexible 25/40/60/90-minute practice goals by challenge week; use breaks and let users decline. The separate default deep-work target stays 60 minutes unless they edit it.

### 3.1 Suggested daily timeline

| Time | Routine |
|---|---|
| 05:30 | Wake, water, log sleep and yesterday's bedtime phone habit after the phone-free window |
| 05:40 | Meditation (20 min), without needing to unlock the phone |
| 06:00 | Workout or recovery (30 min) |
| 06:30 | Shower; first phone-free hour ends around 06:30 if waking at 05:30 |
| 06:45 | Skill learning (60 min) |
| After sunrise | Sunlight / walk (15 min), adjusted around local schedule |
| 07:45 | Breakfast |
| Daytime | College / work and normal responsibilities |
| 18:00 | Deep work (60 min) |
| 19:00 | Dinner |
| 19:45 | Reading (30 min) |
| 20:15 | Quiet time (10 min) |
| 20:25 | Journal and daily check-in (5 min) |
| 20:30 | Put away phone |
| 21:30 | Bedtime |

The app should not interrupt a phone-free period with habit prompts. Batch missed morning tasks into a later quick check-in. Permit manual offline activity recording after the fact. Reminders during phone-free windows are disabled by default.

---

## 4. User journeys and navigation

### 4.1 Information architecture

Use a five-tab bottom navigation with labeled icons. A challenge is reached from Today or Progress, not an extra sixth tab.

```text
App
├── First launch
│   ├── Welcome
│   ├── Choose challenge / start date
│   ├── Review habits and goals
│   └── Set reminders (optional) → Today
├── Today
│   ├── Day picker / past day review
│   ├── Challenge detail and 30-day calendar
│   ├── Habit check-in sheet
│   ├── Daily routine timeline
│   └── Evening check-in
├── Habits
│   ├── Habit list / filters / reorder
│   ├── Add or edit habit
│   └── Habit detail and history
├── Focus
│   ├── Choose activity and duration
│   ├── Timer (active / paused / finished)
│   ├── Session history
│   └── Reading library and book detail
├── Progress
│   ├── Weekly / challenge / custom range
│   ├── Calendar and per-habit insights
│   └── Challenge completion report
└── More
    ├── Reading library shortcut
    ├── Journal and daily reflection history
    ├── Routine and reminders
    ├── Settings / accessibility / privacy
    └── Export / restore / delete data
```

### 4.2 Primary flows

**First launch:** Welcome → pick template → start today/tomorrow/custom date → customize → start → dashboard. No mandatory permissions or login.

**Habit logging:** Today → tap checkbox for simple habit OR tap habit row for detailed log → validate and save → immediately update dashboard → show Undo action. Do not open a modal for a simple checkmark.

**Focus session:** Focus → choose mode and target → Start → Pause/Resume if needed → finish or stop → review actual time → Save → habit progress updates once.

**Day review:** Today date strip or Progress calendar → selected date → view recorded values and pending items → edit past data → recompute affected metrics.

**Challenge completion:** After Day 30 ends in challenge timezone → show review banner → review last day (including deferred bedtime confirmation) → view report → archive or start a new challenge. Retain past history.

---

## 5. UI/UX design system

### 5.1 Visual identity

Use a premium productivity aesthetic: deep charcoal, restrained emerald accents, generous negative space, soft borders and crisp typography. Provide a matching light theme. The first launch should default to system theme, with an explicit Dark / Light / System option.

Avoid glossy gradients, excessive glass effects, oversaturated charts, animated confetti on every task, motivational quote carousels and tiny text. Use one clear action per surface.

### 5.2 Color tokens

| Token | Dark | Light | Usage |
|---|---|---|---|
| background | `#0E1318` | `#F5F7F6` | Screen background |
| surface | `#171E25` | `#FFFFFF` | Cards and sheets |
| surfaceRaised | `#202A32` | `#EAF0ED` | Selected and raised elements |
| textPrimary | `#F2F5F4` | `#15231E` | Main content |
| textSecondary | `#A5B3B0` | `#52635B` | Supporting text |
| accent | `#5DDBAE` | `#087A55` | Progress, selection, focus |
| onAccent | `#09271D` | `#FFFFFF` | Text on primary buttons |
| border | `#34434A` | `#D9E2DE` | Subtle separators |
| warning | `#F4C77C` | `#8F5605` | Optional attention states |
| error | `#FF9A99` | `#B4232C` | Validation / data errors |

All color pairs must be tested for contrast in their actual contexts. Completed states include a check icon and label; missed/skipped states use text, not color alone. Decorative borders are not relied upon to identify controls.

### 5.3 Typography and layout

- Typeface: system Roboto initially; optional bundled Manrope or Inter with license verification. Never fetch fonts at runtime for MVP.
- Display numbers 40–48sp / semibold, tabular numerals for timers.
- Screen titles 26–28sp / bold; section headings 18–20sp / semibold.
- Body 14–16sp / regular; captions 12–13sp only for supplementary information.
- 4dp base spacing; common steps 8, 12, 16, 20, 24, 32dp.
- Screen horizontal padding 20dp; compact devices 16dp.
- Card radius 20dp; control radius 12–16dp; chips fully rounded.
- Touch targets at least 48×48dp; support system font scaling, no clipped fixed-height rows.
- Use SafeArea and keyboard-aware sheets; avoid placing actions under system navigation.
- Responsive content: 360dp small phones, 390–430dp typical phones, 600dp+ tablet layouts with navigation rail and constrained reading width.

### 5.4 Motion and haptics

Use 150–250ms subtle transitions; animate progress only after user input, not on every launch. Respect reduced-motion settings and provide optional light haptics. Avoid sound or vibration by default during meditation and quiet hours.

### 5.5 Reusable components

| Component | Behavior / states |
|---|---|
| `AppScaffold` | Safe-area layout, consistent navigation, responsive width |
| `ProgressRing` | Actual completed/eligible counts, accessible text, zero-state |
| `HabitTile` | Icon, label, target, current value, pending/partial/completed/missed/excused state |
| `DateStrip` | Today marker, selected date, swipe or arrows, future dates read-only |
| `TimelineItem` | Time, task, status, optional quick action |
| `MetricCard` | Value, unit, denominator/date range, no false precision |
| `HabitLogSheet` | Mode-specific controls, Save, Cancel, error handling |
| `TimerDisplay` | Large tabular digits, accessible control labels, reduced motion |
| `EmptyState` | Explanation and a specific action |
| `UndoSnackbar` | Short-lived Undo backed by a reversible transactional edit |
| `CalendarCell` | Date/day number, state icon, completion ratio, descriptive semantics |
| `ConfirmationDialog` | Destructive or irreversible actions only |

---

## 6. Screen-by-screen design and behavior

Wireframes below are textual layout references, not final rendered mockups. Respect the design tokens in implementation.

### 6.1 Welcome and onboarding

**Welcome:** centered simple ring/target mark, wordmark FOCUS30, short value proposition, primary `Start my challenge`, secondary `Restore backup`. No account button.

**Setup:** three short steps with `1 of 3` indicators. Step 1 chooses start date and 30-day duration. Step 2 previews all 16 habits with editable toggle/goal. Step 3 offers notification time preferences and quiet hours. Show permission prompt only after user enables reminders. User can skip optional steps. Challenge creation is transactional; pressing Start repeatedly must not create duplicates.

### 6.2 Today dashboard — flagship screen

```text
┌──────────────────────────────────┐
│ FOCUS30                   [gear] │
│ Good morning                     │
│ Friday, 11 December              │
│ [ M ][ T ][ W ][ T ][ F ][ S ]   │
│ ┌──────────────────────────────┐ │
│ │ DAY 08 / 30         8 / 16   │ │
│ │ 30-day challenge     ◯ 50%   │ │
│ │ [View challenge →]           │ │
│ └──────────────────────────────┘ │
│ NEXT UP                          │
│ 06:45 • One skill hour    Start │
│ TODAY'S ROUTINE          All (16)│
│ ☑ Wake up         05:30          │
│ ☑ Meditation      20 / 20 min    │
│ ◐ Workout         15 / 30 min   │
│ ○ Reading          0 / 30 min    │
│ ○ No added sugar   Confirm later│
│ [Evening check-in]               │
│ Today  Habits  Focus  Progress More│
└──────────────────────────────────┘
```

Illustrative dates and values only. Header adapts to time of day. Main challenge card shows day index, completion ratio and denominator. For a pre-start challenge, show countdown and start date instead of fabricated progress. Once completed, replace next-day navigation with final report access.

- Sort by configured routine order within Morning / Day / Evening / Anytime groups.
- Next Up: first unfinished eligible scheduled item at or after now, otherwise earliest overdue incomplete scheduled task; exclude avoidance habits awaiting end-of-day confirmation and excused items.
- Row tap opens details; checkbox quick action toggles explicit binary completions. Timed and numeric habits open the correct input sheet; `Start` launches timer when supported.
- Collapse completed group optionally, never hide incomplete habits without an active filter.
- Date strip navigates history; future check-ins disabled. A selected past date is clearly labeled with a `Back to today` action.
- Offline is normal, so don't display a permanent alarming offline banner.

### 6.3 Habit management

List with category chips (Mind, Body, Digital, Learning, Nutrition, Custom). Each row shows icon, name, frequency, current goal and archive status. Add via prominent `+` action; edit and reorder using accessible alternatives to drag-and-drop.

**Create/edit fields:**
- Name (1–80 characters), optional description (up to 500), category and icon.
- Tracking type: checkbox, avoidance, duration, count, or time-at/before.
- Unit and positive goal where applicable; duration in whole minutes for habit targets, seconds internally for sessions.
- Schedule: every day or selected weekdays (at least one); optional time of day; sort order.
- Reminder toggle/time, optional notes, active-from date.
- Edit preview: `Changes apply from today / tomorrow` (future and unlogged eligible items only; see revision rules).
- Archive confirmation retains history; no destructive deletion by default. Type changes require creating a new habit if history exists.

**Habit detail:** 7/30-day completion, recent logs, streak, scheduled days, target history and edit action. No pressure to maintain a perfect streak.

### 6.4 Habit log bottom sheet

| Type | Inputs | Save behavior |
|---|---|---|
| Checkbox | Done / Not done / Excused / Clear | Explicit status; optional note |
| Avoidance | Met goal / Did not meet / Excused / Clear | Same-day preliminary or final confirmation; no automatic success |
| Duration | Minutes, add session, manual correction | Store total manual contribution plus linked sessions; never double-count |
| Count | Stepper and numeric input | Nonnegative integer, complete if target reached |
| Time | Actual local clock time | Complete if at/before goal time; show recorded time |

If a past date is edited, show `Editing [date]` and update historical metrics on save. Undo must restore the previous record, not merely toggle a displayed icon.

### 6.5 Challenge calendar and day review

Hero displays `Day n of 30`, elapsed dates, challenge completion and remaining days. A 7-column calendar aligns dates with weekdays; only days within challenge have a numbered cell. Status legend: future, current, completed, partial, missed, excused/no scheduled habits. Include percent and status semantics for screen readers.

Selecting a day opens the snapshot of its scheduled habits. Avoidance and previous-night confirmations can be pending. Start and end dates remain fixed once a challenge begins (allow correction only before start or via explicit new challenge). One active challenge at a time in MVP.

### 6.6 Focus timer

```text
┌──────────────────────────────────┐
│ ‹ Focus                    [⋮]  │
│ [Deep work] [Skill] [Meditate]   │
│ [Reading] [Custom]              │
│                                  │
│          ┌──────────┐            │
│          │  24:18   │            │
│          │ remaining│            │
│          └──────────┘            │
│        One task at a time        │
│      [Pause]     [Finish]        │
│        Session history           │
└──────────────────────────────────┘
```

Preset durations: deep work 25/40/60/90 min; skill 60; meditation 20; reading 30; custom 1–180 minutes. Duration and activity can be adjusted before start. Optional skill label (Japanese, Coding, UPSC, etc.).

- One active timer globally. Starting another offers finish/save, discard with confirmation, or return to existing session.
- States: idle → running → paused → running → finished/awaiting review → saved or discarded.
- App backgrounding does not pause the timer. No artificial claim that background activity equals focused work. Ask user to confirm actual minutes on finish.
- Store elapsed time at pause plus running anchor; do not persist every tick. On return, calculate from anchors; clamp countdown at target and enter review, never accrue unbounded time.
- User can stop early and save actual duration. Discarding saves no habit credit.
- Optional completion notification; no dependency on background per-second Dart execution.
- Phone-free habits can be logged manually without timer use.

### 6.7 Reading library

The reading habit is part of Today, and detailed book tracking lives under Focus and More. Screen header `Reading`, weekly minutes and pages, active book card, book list with `Reading / Finished / Want to read` filters.

Book fields: title, optional author, optional total pages, current page, status, optional cover (local picker in P1), created/finished timestamp. No external book API required.

Reading session: select book (optional), start timer or add manual minutes, optionally enter pages read or ending page, notes optional. Update book page and reading session atomically. If total pages exists, progress cannot exceed it; rereading may add pages read without advancing current page when user selects reread. Completing a book does not force habit completion unless daily minutes meet goal. Keep session history when a book is archived.

### 6.8 Progress and insights

Default range `This week`; controls `7 days`, `30 days`, `Challenge`, `Custom`. Clearly label incomplete current day and exclude future dates. Metrics:
- Habit completion rate (completed scheduled habit-days / eligible habit-days).
- Days with all eligible habits completed.
- Focus minutes, reading minutes, meditation minutes, workout minutes and skill minutes by day.
- Current/best per-habit streak, challenge streak (defined below).
- Optional self-rated focus, energy and sleep trends; gaps shown as gaps, not zero.

Charts: line or bar chart with labeled axes and tappable values, 30-day calendar heatmap with legend, per-habit horizontal bars. Provide a text/table alternative and avoid misleading 3D charts. Show actual values and date range; use `Not enough data` for sparse insights.

### 6.9 Journal and daily reflection

A calm full-width writing screen with date selector, free-text journal, optional self-rating (1–5) for focus/energy/sleep quality and tomorrow's priority. Ratings are optional, neutral, and not medical scores. Save draft locally as the user types (debounced); explicit Save finalizes and may mark the journal habit complete. Empty draft is not a completed journal. Support explicit simple checkbox completion for users journaling on paper. Never send journal content to crash analytics or notifications. Offer `Delete entry` with confirmation and recompute only automatically derived journal credit.

### 6.10 Settings and reminders

- Theme: System / Light / Dark; reduced motion follows device by default.
- 12/24-hour format, first day of week, challenge timezone display, routine order.
- Reminder settings: global enable, per-habit toggles, morning/evening check-in, quiet hours, optional generic lock-screen text.
- Privacy: plain-language local-data explanation, export/restore, delete all data, optional app lock in P1.
- About: version, licenses, support contact (configure before release), privacy policy, limitations.

### 6.11 Final challenge report

Present completed days, eligible habits, completion percentage, total focus/reading/meditation minutes, best consistent habits, and self-reported focus trend (if sufficient data). Compare days 1–7 and 24–30 only if both windows have at least 3 self-ratings; show sample sizes and do not infer causality. Offer export, repeat challenge with template, or continue with a new routine. Use supportive neutral wording, e.g. `You logged 24 days. Keep the habits that worked for you.`

---

## 7. Functional rules and edge cases

### 7.1 Challenge date handling

- A challenge uses a fixed IANA timezone ID selected at start (default device timezone, e.g. Asia/Kolkata). `local_date` is an ISO `YYYY-MM-DD` date in that zone, not UTC midnight.
- Start date is inclusive; end date = start + 29 calendar days. Day number = calendar-day difference + 1, valid 1–30. Never divide UTC milliseconds by 86,400,000 for calendar-day arithmetic.
- Device timezone changes do not rewrite history or change the running challenge timezone. Show the chosen zone in settings and schedule reminders consistently with that zone. New challenges may choose another zone.
- A habit-day belongs to its chosen date; sleep is logged on waking date; bedtime phone-free confirmation belongs to the previous evening date. Permit that confirmation after midnight and after the final challenge day.
- Refresh derived Today on app resume and date-boundary events while open. No midnight background job required for correctness.
- A timer's date is fixed when started; if it crosses midnight, show date attribution during review and allow a deliberate correction. MVP assigns the entire session to one selected eligible date; no automatic splitting.

### 7.2 Habit status model

Store explicit user events/values and derive display status; do not rely on a nightly reset.

| Status | Meaning |
|---|---|
| Future | Scheduled after current challenge-local date; not editable |
| Pending | Eligible today and not resolved |
| Partial | Some measurable progress but below goal |
| Completed | Explicit positive confirmation or target met |
| Missed | Past eligible unresolved or below target, or explicit unmet confirmation |
| Excused | Explicitly skipped for a user-selected reason; excluded from eligible denominator |
| Not scheduled | No occurrence for that day |

Past unresolved avoidance is shown as `Not confirmed` within missed/unmet counts, not as proof the user consumed sugar or used social media. Future data excluded. Today's pending night-phone check-in is marked as awaiting confirmation until next morning. If edited, recompute all affected summary values immediately.

### 7.3 Historical goal revisions

Each habit has dated revisions. At challenge creation, generate occurrence snapshots for the 30 calendar days using selected schedules. Store stable IDs, revision and goal metadata for each occurrence. For edits, default to tomorrow; allow today only when the occurrence has no log or linked session. Rebuild future unlogged occurrences in a transaction, preserve historical logged occurrences and past denominators. Archived habits stop generating future occurrences; history remains visible. Adding a habit mid-challenge starts prospectively. Never re-score earlier days against changed targets. Outside an active challenge, habit tracking can continue as standalone occurrences generated on demand.

### 7.4 Calculations

```text
eligible(day) = scheduled occurrences minus excused occurrences
completed(day) = eligible occurrences whose derived status is completed
completion(day) = completed(day) / eligible(day) * 100
                  (null if eligible == 0)
period_completion = sum(completed) / sum(eligible) * 100
                    (null if no eligible occurrences)
```

Example: 16 scheduled, 2 excused, 10 completed, 2 partial, 2 pending → 10/14 = 71.4%. UI rounds to 71%, detail preserves counts. Partial duration is displayed separately; it does not count as a completed habit. Show exclusions so users understand the denominator. If all are excused, label `No eligible habits` rather than 100% or 0%.

- **Current habit streak:** consecutive eligible scheduled occurrences completed, skipping non-scheduled/excused days; current unresolved day does not break streak until closed. Explicit unmet on today breaks current streak. If no completed occurrence, 0.
- **Best habit streak:** longest such historical run. Historical edits recompute it.
- **Challenge all-goals streak:** consecutive challenge days with all eligible habits complete; excused-only days are neutral and add no count; current unresolved day does not break it until closed. Report streak unit as qualifying days, not elapsed calendar days.
- **Deferred confirmations:** previous-night phone habit has grace until next evening check-in (default 20:25 challenge time); challenge reports may remain provisional until this deadline after Day 30. A manual edit later still updates reports.
- **Focus total:** sum accepted sessions in deep work, skill and custom-focus modes, excluding meditation and reading; display mode breakdown to avoid double counting. Manual duration contributions can be shown separately or included in `logged focus minutes` only if labeled consistently; MVP includes manual deep-work/skill minutes with sessions, never both for the same activity.
- **Self-rated focus trend:** average of available 1–5 values; no score if none. Do not impute missing values. Label `self-reported`.

### 7.5 Logging and data integrity

For duration habits, use integer seconds internally. `actual_seconds = manual_seconds + sum(accepted linked sessions)`. Manual entry is clearly labeled as additional minutes; offer correction by editing sessions or manual contribution, never silently replace session-derived totals. Read-only display total uses floor minutes (optionally show seconds for less than one minute); goal completion compares seconds. Partial logs allowed, including zero. An excused status cannot coexist with active credit; prompt to clear or remove excuse before saving credit. Clearing an occurrence with sessions requires explicit unlink/delete decision. Deleting a session recalculates linked habit progress and reading stats. Use unique idempotency keys and transactions to avoid duplicates from double taps or app relaunch.

---
## 8. Technology stack and architecture

### 8.1 Recommended stack

| Layer | Technology | Reason |
|---|---|---|
| Client | Flutter / Dart, stable SDK | Android-first and reusable cross-platform UI |
| Design | Material 3 with custom theme tokens | Accessible foundations with distinctive styling |
| State / DI | Riverpod (`flutter_riverpod`) | Feature-scoped reactive state and testable dependency injection |
| Navigation | `go_router` | Declarative routes, nested tab shells and notification deep links |
| Persistence | SQLite via `drift` | Typed relational queries, migrations and reactive streams |
| Lightweight preferences | `shared_preferences` | Non-critical theme / UI preferences only |
| Notifications | `flutter_local_notifications`, `timezone`, device timezone adapter | Local reminders and timezone-aware schedules |
| Charts | `fl_chart` | Simple labeled progress charts; provide text alternatives |
| IDs | `uuid` | Stable local identifiers and idempotency |
| File export | `path_provider`, platform file picker/share adapter | User-selected export/import without broad storage access |
| Tests | `flutter_test`, `integration_test`, fake time/database adapters | Business-rule, widget and device coverage |
| Source / CI | Git, GitHub, GitHub Actions | Reproducible builds and review |

These packages are candidate implementation choices, not a verified compatibility lockfile. Select compatible stable versions at implementation, review licenses and package health, pin the application lockfile, and test native builds before committing to release. Do not use both Drift and sqflite for the same database. Do not add Firebase, AWS, a REST API or a backend to the MVP. A local-only design has no required server hosting fees, although distribution and developer tooling may have costs.

### 8.2 Architecture

Use feature-first organization with MVVM-inspired view models, repository interfaces and narrowly scoped domain services. Keep business rules pure Dart where practical. SQLite is the source of truth, not in-memory checkbox state. Views observe repository streams and call view-model commands; they never execute SQL directly.

```mermaid
flowchart TD
    U[Flutter screens and shared components] --> V[View models / Riverpod providers]
    V --> D[Domain rules and use cases]
    D --> R[Repository interfaces]
    R --> DB[(Drift / SQLite)]
    D --> N[Notification scheduler adapter]
    N --> OS[Android notification APIs]
    D --> T[Clock and timer adapter]
    D --> F[Backup / export service]
    F --> FS[User-selected file]
```

- **UI layer:** presentation, accessibility semantics, transient state, input handling.
- **Domain layer:** challenge date policy, habit status calculation, streak engine, timer state machine, revision policy, validation.
- **Data layer:** typed tables, DAOs, migrations, repository implementations, transactions.
- **Platform services:** clock, notifications, file selection, sharing, lifecycle and optional haptics.
- **Dependency direction:** UI → domain → abstractions; platform/data implement abstractions; no domain dependency on widgets.

### 8.3 Project structure

```text
focus30/
  android/
  ios/
  assets/
    icons/
    fonts/                         # optional, licensed
  lib/
    main.dart
    app/
      app.dart
      bootstrap.dart
      router.dart
      providers.dart
    core/
      theme/
        app_colors.dart
        app_typography.dart
        app_theme.dart
      ui/
        components/
      time/
        app_clock.dart
        local_date.dart
      errors/
      validation/
      platform/
        notification_service.dart
        file_service.dart
    data/
      database/
        app_database.dart
        tables/
        daos/
        migrations/
      repositories/
      backup/
    features/
      onboarding/
      today/
      habits/
      challenge/
      focus/
      reading/
      journal/
      progress/
      settings/
        # Each feature: domain/ and presentation/ as appropriate
  test/
    unit/
    repository/
    widget/
    fixtures/
  integration_test/
  docs/
  pubspec.yaml
  analysis_options.yaml
  README.md
```

Organize by responsibilities, not by excessive abstraction. A simple feature may need only a repository and view model. Keep shared domain objects and repositories in one place; avoid duplicates across features.

### 8.4 Routes

| Path | Destination |
|---|---|
| `/onboarding` | First-run flow |
| `/today?date=YYYY-MM-DD` | Today / selected date |
| `/habits` | Habit manager |
| `/habits/new` | Add habit |
| `/habits/:id` | Habit detail / edit |
| `/challenge/:id` | Challenge calendar |
| `/challenge/:id/report` | Final report |
| `/focus` | Timer setup / active session |
| `/focus/history` | Saved sessions |
| `/reading` | Books |
| `/reading/:id` | Book detail |
| `/progress` | Analytics |
| `/more` | Settings menu |
| `/journal?date=YYYY-MM-DD` | Reflection |
| `/settings/reminders` | Reminder settings |
| `/settings/data` | Backup / privacy controls |

Validate all deep-link IDs and dates. If the target no longer exists, navigate to Today with a non-intrusive explanation. No externally exposed write actions through URL parameters.

---

## 9. Data model

### 9.1 Logical SQLite schema

The following is a logical schema for typed Drift tables, not a complete migration script. Use foreign keys, constraints, UTC audit timestamps, transactional migrations and parameterized SQL. Enable foreign-key enforcement for every database connection.

| Table | Important fields and constraints |
|---|---|
| `challenges` | `id TEXT PK`, `name`, `start_date`, `duration_days > 0`, `timezone_id`, `lifecycle` (active/archived/cancelled), `created_at_utc`, `archived_at_utc NULL`; one active challenge via partial unique index |
| `habits` | `id TEXT PK`, `seed_key NULL UNIQUE`, `created_at_utc`, `archived_from_date NULL`, `category`, `icon_key`, `sort_order` |
| `habit_revisions` | `id TEXT PK`, `habit_id FK`, `effective_from_date`, `name`, `description`, `tracking_type`, `target_seconds NULL`, `target_count NULL`, `target_minute_of_day NULL`, `weekday_mask`, `scheduled_minute NULL`, `confirmation_policy`; unique `(habit_id,effective_from_date)` |
| `habit_occurrences` | `id TEXT PK`, `habit_id FK`, `revision_id FK`, `challenge_id FK NULL`, `local_date`, `timezone_id`, snapshot of name/type/target/category/order/schedule/confirmation policy; unique `(habit_id,local_date,timezone_id)` for MVP; challenge id may be attached to existing compatible same-date unlogged occurrence |
| `habit_logs` | `occurrence_id TEXT PK/FK`, `explicit_result NULL` (met/unmet/excused), `manual_seconds DEFAULT 0`, `count_value NULL`, `actual_minute_of_day NULL`, `note NULL`, `updated_at_utc`; validate against occurrence type |
| `sessions` | `id TEXT PK`, `occurrence_id FK NULL`, `mode`, `activity_label NULL`, `book_id FK NULL`, `local_date`, `timezone_id`, `started_at_utc`, `ended_at_utc NULL`, `target_seconds`, `actual_seconds`, `state`, `pages_read NULL`, `start_page NULL`, `end_page NULL`, `note NULL`; one active/paused/review session via partial unique index |
| `timer_state` | `session_id TEXT PK/FK`, `accumulated_seconds`, `running_since_utc NULL`, optional monotonic anchor / boot identity where supported, `updated_at_utc`; only one timer state row while active |
| `books` | `id TEXT PK`, `title`, `author NULL`, `total_pages NULL`, `current_page DEFAULT 0`, `status`, `archived_at_utc NULL`, `created_at_utc`, `finished_at_utc NULL` |
| `daily_reflections` | `local_date`, `timezone_id`, `journal_text`, `tomorrow_priority`, `focus_rating NULL`, `energy_rating NULL`, `sleep_quality NULL`, `state` (draft/saved), `updated_at_utc`; composite PK `(local_date,timezone_id)`; rating 1–5 |
| `reminders` | `id TEXT PK`, `habit_id FK NULL`, `kind`, `enabled`, `minute_of_day`, `weekday_mask`, `notification_id INTEGER UNIQUE`, `updated_at_utc` |
| `app_settings` | `key TEXT PK`, `value_json`, `updated_at_utc`; critical preferences stored transactionally here |
| `schema_metadata` | `key TEXT PK`, `value TEXT`; export version and seed version; use Drift schema version for migrations |

Choose FK delete behaviors deliberately: normally restrict deleting habits with history; allow explicit whole-data reset to delete child rows before parents. Optional book link may become null on a deliberate book deletion; archive preferred. Validate that a session's linked occurrence has matching date, timezone and compatible tracking type. A single session can link to only one occurrence. Nonnegative durations/counts, minute-of-day 0–1439, valid weekday bitmask, valid calendar dates and target-type consistency are required.

**Indexes:** `habit_occurrences(challenge_id,local_date)`, `habit_occurrences(habit_id,local_date)`, `sessions(local_date,timezone_id,state)`, `sessions(occurrence_id,state)`, `sessions(book_id,local_date)`. Use parameterized queries; no SQL string interpolation from input.

**Overlap rule:** no two challenges can overlap in time in MVP. Starting a new challenge requires prior active challenge to be archived or explicitly cancelled, and date range must not intersect retained challenge dates (in their respective challenge-local date labels). Standalone history can be shown alongside challenge data but must never duplicate credit. Conflicting existing logged occurrences require a clear choice to retain them outside the new challenge or pick a later start date; do not silently overwrite.

### 9.2 Repository contracts (illustrative)

```dart
abstract interface class HabitRepository {
  Stream<List<HabitDay>> watchDay(LocalDate date, String timezoneId);
  Future<void> saveLog(HabitLogCommand command);
  Future<void> reviseHabit(HabitRevisionCommand command);
  Future<void> archiveHabit(String habitId, LocalDate effectiveFrom);
}

abstract interface class FocusRepository {
  Stream<FocusSession?> watchActiveSession();
  Future<String> start(StartSessionCommand command);
  Future<void> pause(String sessionId);
  Future<void> resume(String sessionId);
  Future<void> finish(String sessionId);
  Future<void> accept(SessionReviewCommand command);
  Future<void> discard(String sessionId);
}

abstract interface class ChallengeRepository {
  Stream<Challenge?> watchActive();
  Future<String> create(CreateChallengeCommand command);
  Future<ChallengeSummary> summarize(String challengeId);
  Future<void> archive(String challengeId);
}
```

`HabitDay`, commands, and `LocalDate` are application-defined types. These examples are interfaces to implement, not standalone compilable code. Commands carry stable IDs, validated inputs and expected previous state when necessary. Map typed domain failures (invalid input, missing record, conflicting update, storage error) to clear UI messages; preserve data on failure.

### 9.3 Example seed payload

```json
{
  "seedVersion": 1,
  "templateName": "30-Day Focus Challenge",
  "durationDays": 30,
  "habits": [
    {"key":"wake","name":"Wake up at 5:30 AM","type":"time_at_or_before","targetMinute":330,"scheduleMinute":330},
    {"key":"read","name":"Book reading","type":"duration","targetSeconds":1800,"scheduleMinute":1185},
    {"key":"meditate","name":"Meditation","type":"duration","targetSeconds":1200,"scheduleMinute":340},
    {"key":"social","name":"No social media / reels","type":"avoidance","confirmationPolicy":"evening","scheduleMinute":1225}
  ]
}
```

This sample contains four of the 16 seeds; implement the complete table in section 3. Use stable `seed_key` values and deterministic versioned seeding; never recreate deleted or edited defaults on each launch. Support cancellation during onboarding without leaving partial data.

---

## 10. Timer implementation details

Use an injected clock and a state machine with durable transitions. UI ticking is only a display concern.

```text
start:
  validate no active session, create session and timer state in one transaction
  accumulated = 0; anchor = now
  schedule optional completion notification after commit

while running:
  elapsed = accumulated + max(0, now - anchor)
  remaining = max(0, target - elapsed)
  when remaining == 0: transition to awaiting_review, clamp at target

pause:
  persist min(target, elapsed); clear anchor; set paused
  cancel pending timer notification

resume:
  set anchor = now; set running; reschedule remaining time

finish / restore:
  calculate elapsed from persisted state; clamp at target
  transition to awaiting_review; ask for actual completed time

accept:
  validate final minutes, linked occurrence and book progress
  save session + book update + remove timer state atomically
  habit totals derive from accepted linked sessions
  cancel completion notification; repeating accept is a no-op
```

Use a monotonic elapsed-time source when available within the same boot to avoid wall-clock changes. Persist UTC anchors as cross-reboot fallback and detect obviously inconsistent or negative elapsed values; show a `Check session time` review instead of granting credit automatically. Do not claim wall-clock fallback is tamper-proof. Reconcile pending review on relaunch. If persistence fails, keep the user's session state and allow retry. Do not start a timer against future dates, excused occurrences or an incompatible target type without explicit correction.

---

## 11. Reminders and Android behavior

### 11.1 Permission and scheduling policy

- Request notification permission only after the user enables a reminder (Android 13+ runtime permission where applicable). If denied, all tracking still works; show an optional settings shortcut.
- Use ordinary inexact local scheduling for routine reminders by default. Android power management, app force-stop, reboot and vendor restrictions can delay or suppress delivery. Do not market these as guaranteed alarm-clock alerts.
- Do not request `USE_EXACT_ALARM` or broad accessibility, usage access, overlay, contacts, location, SMS or storage permissions for MVP. Use an existing device alarm for waking at 05:30. If exact focus-timer alerts become essential, separately review Android permission requirements and Play policy before implementing.
- The timer display remains correct without notifications. If reliable background alerting is not available, communicate the limitation when the user enables it.
- Persist reminder configuration in the DB; use stable platform notification IDs with collision handling. Reconcile schedules after edits, app launch, timezone/configuration change, and reboot when platform support allows. Cancel archived/disabled items and stale notifications.
- Schedule the next bounded set of reminders (e.g. seven days) and replenish on app open and supported system events. Document that an unopened app may stop delivering bounded reminders after the horizon; test an appropriate repeating strategy if needed. Never depend on background execution to mark a habit complete.
- Use separate notification channels for routine reminders and timer completion, optional sound/vibration, generic privacy-safe lock-screen text and no notification spam.

### 11.2 Default notification plan

| Time | Notification | Default |
|---|---|---|
| 06:35 | Morning check-in: log your routine when ready | Optional |
| 18:00 | Your focus session is ready | Optional |
| 19:45 | Time for reading | Optional |
| 20:25 | Quick daily reflection | Optional |
| 20:30–06:30 | Quiet hours (cross-midnight) | Suppress routine prompts |

No mandatory wake-up reminder or 16 daily alerts. Notifications must respect quiet hours, including wrap across midnight. Timer completion may bypass the app's quiet-hours filter only if explicitly enabled for that session; system DND remains authoritative. Reschedule using timezone-aware calendar calculations instead of fixed 24-hour intervals.

---

## 12. Privacy, security and backups

### 12.1 Security model

- No account, backend, telemetry, ad SDK or internet-dependent functionality in MVP. Review merged manifest and dependencies to ensure release behavior matches this claim.
- Store private data in app-internal storage protected by the OS sandbox. SQLite is not inherently encrypted; do not claim encryption at rest beyond actual device/platform protection. Add database encryption only after separate threat-model and recovery review.
- Keep logs free of journal content, book notes, ratings and personal schedules. No sensitive data in screenshots used for testing or support.
- Optional biometric/PIN app lock is a UI access barrier, not database encryption; use OS authentication and review backup/recents behavior if introduced.
- Prevent unintended automatic cloud backup of personal DB and journal by configuring Android backup/data extraction rules; verify cloud and device-transfer behavior on supported Android versions. Explain that uninstall or device loss can erase local data.
- Use signed release builds, secure signing-key storage, dependency audit and least privilege. Never commit keystores, passwords or user backups to Git.

### 12.2 Export / restore

**JSON backup envelope:** `format: focus30-backup`, `schemaVersion`, `exportedAtUtc`, `appVersion`, `data` object containing all durable tables (excluding transient timer state), with consistent IDs and referential relationships. Block full backup/restore during active or unreviewed timer, or require finish/discard first. Export from a consistent database snapshot. Include journal text only in full backup with explicit warning that the file is readable unless encryption is separately implemented. CSV export is analytics only, excludes private notes by default, and mitigates spreadsheet formula injection for user-entered text.

**Restore sequence:** choose file → size and format checks → validate supported version, row counts, dates, types, unique keys and foreign keys → show counts and explicit replace warning → stage import → transactional replacement → rebuild schedules → refresh UI. Reject unsupported newer formats, malformed JSON, duplicate IDs and invalid links before modifying existing data. For MVP, replace only; no merge/conflict-resolution UI. Offer export of current data first. Use bounded input size (e.g. 20 MB, adjustable after testing); don't execute imported strings or file paths. Failed restore leaves original DB intact. Do not restore native notification IDs without collision validation.

**Delete all data:** confirm clearly, cancel app notifications, close and clear DB/private files/preferences, return to onboarding, and explain that exported copies remain wherever the user saved them. Do not promise forensic secure erasure.

### 12.3 App store privacy statement

Document actual data practices before publishing. Disclose local storage, optional user-initiated export, notification permissions, retention/deletion and any future SDK changes. Verify Play Data safety declarations and privacy policy against final release manifest and network behavior; do not blindly claim that no data is collected if analytics or cloud features are introduced.

---

## 13. Error handling and non-functional requirements

| Scenario | Required behavior |
|---|---|
| First launch / empty history | Useful setup CTA and honest zero states |
| Database initialization failure | Retry and non-destructive recovery guidance; never auto-wipe |
| Write failure / storage full | Keep draft or prior value; show retry, no false success |
| Invalid input | Inline message and accessible focus; preserve entered values |
| Notification denied | Tracking unaffected; optional settings link |
| Duplicate save / rapid taps | Disable in-flight action and enforce unique DB constraints |
| App killed during timer | Restore timer/review from persisted anchors |
| Clock or timezone change | Stable date attribution; review uncertain elapsed time |
| Interrupted migration | Transaction rollback or tested recovery, no silent deletion |
| Future day selected | Read-only schedule preview |
| No eligible habits | Show N/A; do not divide by zero |
| Archived habit or book | Preserve historical records and reports |

Performance targets (validate on a representative mid-range Android phone, not promises): cold start to usable Today under 2 seconds on a small local dataset; common log interaction under 200ms excluding animations; smooth scrolling near display refresh rate; no network requirement; no perpetual background worker or per-second DB writes. Handle at least 5 years of routine records and 10,000 sessions in test fixtures. Lazy-render long lists and aggregate charts with indexed queries. Support TalkBack, text scaling up to 200%, portrait orientation, tablet adaptation, keyboard navigation where appropriate, and visible focus indicators. Localize strings from the start; English MVP, Tamil optional next release. Use locale-aware number/date formatting and configurable week start.

---

## 14. Testing and acceptance criteria

### 14.1 Unit and repository tests

- Calendar: start today, future start, month/year boundary, leap day, 30-day inclusive dates, DST, fixed timezone after travel, previous-night grace.
- Habit status: exact target, under/over target, zero duration, explicit unmet, avoidance unconfirmed, excused and all-excused day.
- Metrics: weighted period completion, no future dates, streaks with rest days, historical correction, no double-counting.
- Revisions: target changed tomorrow; logged past unaffected; adding and archiving mid-challenge; type-change guard.
- Timer: pause/resume, finish early, deadline reached, process death, wall-clock jumps, duplicate accept, crash between transaction and notification scheduling.
- Reading: unknown total pages, last page, reread, editing session, archived book, pages validation.
- Persistence: idempotent seed, migration from every supported version, rollback, duplicate IDs, FK validation, transaction failure.
- Backup: export/import round trip, unsupported version, corrupt file, invalid refs, oversized payload, replace failure retains old data.

### 14.2 Widget and integration tests

| ID | Given / when | Then |
|---|---|---|
| AC-01 | Fresh install; skip reminder permission | Start a challenge with editable routine and no login |
| AC-02 | Start on Dec 12, 2026 | Day 30 is Jan 10, 2027; no off-by-one error |
| AC-03 | Check a binary habit and reopen app | Completion persists; Undo restores prior state when invoked |
| AC-04 | Reading goal 30 min; log 20 + 10 min sessions | Habit is complete exactly once; total is 30 min |
| AC-05 | Log 10 manual minutes in addition to 20 session minutes | Total is 30 min; no duplicate session credit |
| AC-06 | Day has 16 scheduled, 2 excused, 10 complete | Dashboard shows 10/14, approximately 71% |
| AC-07 | Edit a habit goal with existing historical logs | Old day retains original target and completion |
| AC-08 | Start timer, lock phone, kill/reopen process | Timer restores accurately or asks user to review uncertain time |
| AC-09 | Deny notifications; use airplane mode | All primary features continue to work |
| AC-10 | Archive a habit | Future occurrences removed, history retained |
| AC-11 | Attempt a corrupted backup import | Existing data unchanged and actionable error shown |
| AC-12 | End Day 30 with pending prior-night confirmation | Report is provisional until grace expires or user confirms |
| AC-13 | Set 200% font size and TalkBack | All essential controls remain readable and operable |
| AC-14 | Delete all local data | Return to onboarding; local app reminders cleared |
| AC-15 | Open Today during phone-free window | No routine prompt generated within quiet hours by default |
| AC-16 | Toggle theme | Entire app changes consistently, selection persists |

Test on an emulator and physical device, including a low/mid-range device and a device with aggressive battery optimization where possible. Test minimum supported Android version, current target Android version and at least one intermediate version. Verify notifications manually because emulator behavior may differ. Run `flutter analyze`, unit/widget tests, migration tests and a signed-release smoke test. Use automated accessibility checks plus manual TalkBack and large-text review.

---

## 15. Development roadmap

Implement vertical slices with acceptance tests. The order below is a suggested sequence, not a delivery commitment or elapsed-time estimate.

| Phase | Deliverable | Exit criteria |
|---|---|---|
| 1. Foundation | Flutter project, routing, design tokens, shared components, CI | Light/dark theme and navigation tested |
| 2. Local data | Drift tables, migrations, seeds, repository interfaces, fake clock | Persistent fixtures, no duplicate seeds, migration tests pass |
| 3. Core tracker | Onboarding, Today, habit CRUD, day picker, logging | AC-01 through AC-03 and revision tests pass |
| 4. Challenge logic | Date policy, calendar, scoring, streaks, archive | Date and denominator tests pass |
| 5. Focus and reading | Timer state machine, manual logs, books, session history | AC-04, AC-05, AC-08 pass |
| 6. Reflection and analytics | Journal, metrics, charts, final report | Privacy and historical correction tests pass |
| 7. Notifications and data | Reminder scheduler, quiet hours, JSON/CSV export/import, reset | AC-09, AC-11, AC-14, AC-15 pass |
| 8. Hardening | Accessibility, responsive design, device tests, performance, release | No unresolved critical bugs; all P0 acceptance criteria verified |

Suggested local setup commands (adapt package ID before release):

```bash
flutter doctor -v
flutter create --org com.example focus30
cd focus30
flutter pub add flutter_riverpod go_router drift drift_flutter
flutter pub add shared_preferences flutter_local_notifications timezone
flutter pub add fl_chart uuid path_provider file_picker share_plus
flutter pub add --dev drift_dev build_runner
# Add a maintained device-timezone adapter after compatibility review.
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

Verify plugin-specific Android Gradle, desugaring, manifest and SDK requirements using the selected package versions. `com.example` is a temporary development organization; choose a unique permanent package ID before distributing. Commit `pubspec.lock` for reproducible application builds. Avoid `--delete-conflicting-outputs` until generated files are understood and source code is committed.

### 15.1 CI workflow

On pull request: checkout → install pinned Flutter stable SDK → dependencies → format check (`dart format --output=none --set-exit-if-changed .`) → code generation verification → analyze → tests. On protected release tags: build signed release app bundle using CI secrets or secure local signing, run smoke checks, retain build artifacts. Never store signing passwords in source. Add dependency and license review before release.

---

## 16. Google Play release checklist

1. Confirm working name availability and choose a permanent unique application ID.
2. Set supported Android versions and current Play target API requirement from official documentation at release time. Do not hardcode an outdated policy target in this specification.
3. Create app icon (simple emerald ring/check on dark background), adaptive icon, splash screen, light/dark screenshots and concise store description. Avoid unsupported medical or brain-rewiring claims.
4. Configure release signing and Play App Signing as appropriate; back up upload key securely.
5. Build and test the signed Android App Bundle: `flutter build appbundle --release` after signing configuration.
6. Prepare accurate privacy policy, Data safety form, content rating, app access answers and any required health-related declarations; review whether actual features trigger additional policies.
7. Verify developer account requirements and testing-track eligibility at submission; complete required testing applicable to the account.
8. Run internal/closed testing with synthetic or voluntarily provided non-sensitive test data. Review crashes, usability, accessibility and notification behavior.
9. Publish only after P0 definition of done is met; use staged rollout where available and monitor release issues without adding undisclosed telemetry.
10. Maintain migration/backup compatibility and document release notes.

---

## 17. Developer handoff / implementation instructions

This section can be pasted into an AI coding assistant or used as an engineering kickoff brief together with the complete document.

> Build FOCUS30 as a production-minded, offline-first Flutter Android application. Treat this Markdown file as the requirements source. Implement the P0 features in the roadmap order using Material 3 custom theming, Riverpod, Drift and go_router. Begin with a working project, design tokens, typed local schema and the 16 default habits. Build real persistence and domain logic before polishing analytics. Do not add Firebase, login, ads, subscriptions, mock productivity scores, unrequested device permissions or network dependencies. Use the provided textual wireframes as layout guidance, not pixel-perfect screenshots. Ensure every visible control performs its actual action; no dummy data in production. Use a fake clock and separate test fixtures for demo data. Implement one feature at a time, run analysis and tests after each feature, document commands and migrations, and report limitations rather than silently dropping requirements. Prioritize accessibility, privacy and reliable data persistence over decoration.

### Definition of done

- [ ] Every P0 screen and navigation destination works with actual local data.
- [ ] All 16 default habits can be customized and tracked with correct input types.
- [ ] Historical goals and challenge dates remain correct across edits and app restarts.
- [ ] Timers, book tracking, journaling and analytics update reliably without double-counting.
- [ ] Dark/light themes, large text and screen-reader labels are verified.
- [ ] Notifications are optional, quiet hours respected, failure states documented.
- [ ] Backup, restore and deletion tested, with clear privacy disclosures.
- [ ] No hardcoded secrets, fake analytics, placeholder buttons or undisclosed network behavior.
- [ ] Unit, repository, widget and device acceptance tests pass.
- [ ] Release bundle built and verified; Play listing and policy checks complete before publication.

---

## 18. References and implementation decisions

Official documentation checked during specification preparation:

- Flutter architecture guide: https://docs.flutter.dev/app-architecture/guide
- Flutter architecture recommendations: https://docs.flutter.dev/app-architecture/recommendations
- Flutter offline-first patterns: https://docs.flutter.dev/app-architecture/design-patterns/offline-first
- Flutter SQL storage architecture: https://docs.flutter.dev/app-architecture/design-patterns/sql
- Flutter database choices: https://docs.flutter.dev/data-and-backend/persistence/choose-a-database
- Flutter accessibility testing: https://docs.flutter.dev/ui/accessibility/accessibility-testing
- Android alarm scheduling and limitations: https://developer.android.com/develop/background-work/services/alarms

Additional official references to consult during implementation/release (requirements can change):

- Android notification permission: https://developer.android.com/develop/ui/views/notifications/notification-permission
- Android backup: https://developer.android.com/identity/data/autobackup
- Flutter Android deployment: https://docs.flutter.dev/deployment/android
- Google Play policy center: https://play.google.com/about/developer-content-policy/
- Drift documentation: https://drift.simonbinder.eu/

**Decisions made without explicit user specification:** FOCUS30 working name, Android-first Flutter stack, local-only MVP, dark emerald visual identity with light alternative, 30-minute default reading goal, 16-habit template from the agreed routine, five-tab navigation, separate skill/deep work credit, optional additional focus timer/journal/backup features, and fixed challenge timezone. All are changeable before development. No rendered mockups, executable app, package compatibility tests, trademark checks or Play approval have been produced by this document; those are subsequent implementation and validation tasks.

**End of specification.**
