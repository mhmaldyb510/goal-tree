# GoalTree rebuild: spec and task tracker

**Current task:** M6 is built. T12, T20 and T26 wait for a try on a real phone. Next to build is T25.

GoalTree is a mobile app where each big goal is a tree: the goal, its sub-goals and small steps. Progress
rises from the steps up, and branches that go quiet are flagged.

**How to use this file**
- Do tasks in order. Tick one only when its **Done when** is true, then update the counts and the log.
- The design is the source of truth for visuals and wording: `The new design.html` (local, not in git)
  and the GoalTree canvas on claude.ai. This file is the source of truth for scope and behaviour.
- If the design changes, record it in [Design versions](#design-versions) and update the tasks first.

## Progress

| Milestone | Tasks | Done |
|---|---|---|
| M1 Foundation | T01–T04 | 4 / 4 |
| M2 Data and logic | T05–T07 | 3 / 3 |
| M3 Main screens (mock data) | T08–T12 | 4 / 5 |
| M4 Firebase and accounts | T13–T17 | 5 / 5 |
| M5 Settings and reminders | T18–T21 | 3 / 4 |
| M6 Mermaid files | T22–T24 | 3 / 3 |
| M7 Release | T25–T27 | 0 / 3 |
| Phase 2 (paid and server features) | P01–P09 | 0 / 9 |

## Decisions made
- Same repository, fresh Flutter scaffold, on branch `rebuild`.
- Firebase Auth and Cloud Firestore. Firestore is the only database. No ObjectBox, no Retrofit, no own server.
- Sign-in is required. No guest mode in this phase.
- **Phase 1** is everything that is free. **Phase 2** is GoalTree Plus, AI and anything needing server code.
- Phase 1 hides every AI and Plus element.
- The app follows the phone language. A language picked in the app overrides it; the default is "Same as phone".
- Android first. iOS, and Apple sign-in with it, come later; hide the Apple button until then.
- Sign-in gets a "Forgot password?" link.
- Paused steps are hidden from "Up next" but still count toward progress.
- Changing email or deleting the account asks the person to sign in again, in a small dialog.
- Signing out with unsent changes (sync off) warns first.
- Consent wording: do not promise that nothing is kept (or use Vertex AI with zero data retention), and say
  "Notes and links saved on your steps" in the never-sent list.
- Every AI call that costs money is counted or limited, including voice, photo and weekly review.
- The first step added under another takes over its progress.

## Open questions
None right now.

## Your tasks (only you can do these)

| # | Task | Before |
|---|---|---|
| U1 | Create the Firebase project; enable Email/Password, Google and Apple sign-in and Firestore. | T13 |
| U2 | If iOS: Apple Developer account and a Mac or cloud build. | T16 |
| U3 | Play Console account, privacy policy page, account deletion request page. | T27 |
| U4 | Phase 2: Blaze plan, AI provider account, RevenueCat, store subscription products. | P01 |
| U5 | Back up the release key (kept outside the repository). Without it, no update can install over an old one. | T27 |

## Rules for every task
`AGENTS.md` applies. In short: data + presentation layers (no domain layer), Cubits with sealed states, one
widget per file and under 150 lines, colors in `lib/core/utils/app_colors.dart`, text styles in
`app_styles.dart`, all text in translation files, mock data source first, packages added with
`flutter pub add`, no AI attribution in commits.

**A task is done when** its own check passes, `flutter analyze` is clean, `flutter test` passes, and its
screens look right in light, dark and Arabic (right to left).

**Tasks marked `E2E`** are done only after an end-to-end test of the running app on the Android emulator over
ADB. Run the on-device tests with
`flutter drive --driver=test_driver/integration_test.dart --target=integration_test/<name>_test.dart -d <device> --keep-app-running`
(screenshots land in `build/e2e/`; without that last flag the app is uninstalled afterwards, with its sign-in and settings), then check the installed app by hand over ADB.

---

## Phase 1 tasks

### M1 Foundation
- [x] **T01 Project setup.** `E2E` Remove the counter app. Create `lib/core/` and `lib/features/<feature>/{data,presentation}`.
  Add base packages. Create `localization_generator.bat`. Add `flutter test` to CI.
  *Done when:* the app opens to an empty shell and CI passes on a pull request.
  CI passed on pull request 11.
- [x] **T02 Theme.** `E2E` Light, dark and black palettes generated from one chosen color (port `shades()` from the
  design). Fonts: Archivo Black and Alexandria for headings, JetBrains Mono for Mermaid text, system font for body.
  *Done when:* a test shows button and link text reach 4.5:1 contrast for all six colors in all three modes.
- [x] **T03 Translations.** Extract English, Arabic, Spanish and French from the design, including plural forms
  and the three proverbs. Generate `LocaleKeys`.
  *Done when:* a test shows all four files have the same keys.
- [x] **T04 App shell.** `E2E` Routing, the three tabs (Goals, Reminders, Settings), right-to-left support, and the
  message bar with **Undo** (6 seconds).
  *Done when:* switching to Arabic mirrors the layout.

### M2 Data and logic (no Firebase needed)
- [x] **T05 Node model and mock data.** Model, data source interface, repository and a mock source seeded with
  the design's three sample goals, with loading, empty and error cases.
  *Done when:* repository tests pass against the mock.
- [x] **T06 Tree rules.** Progress, done, counts, quiet days, stalled and "Up next" (see [Rules](#rules)).
  Paused steps stay out of "Up next". *Done when:* each rule has unit tests.
- [x] **T07 Tree layout.** Port `layout()` and `curve()`: downward, sideways, right to left, folded branches.
  Used by the tree screen and the small tree drawings.
  *Done when:* tests show no two cards overlap for the sample trees in each direction.

### M3 Main screens (mock data)
- [x] **T08 Goals screen.** `E2E` Theme toggle; large card for the first goal (tree drawing, reason, progress, quiet
  badge); other goals; empty state; "Up next" with checkboxes; quote with refresh; "Name a new goal" bar.
  *Done when:* it matches the design with 0, 1 and 3+ goals.
- [x] **T09 Goal and step form.** `E2E` New goal, add step, edit, delete. Title required; reason on goals only;
  description and deadline optional; priority defaults to Medium. Delete removes all children, with Undo.
  *Done when:* create, edit, delete and undo work.
- [x] **T10 Step details.** `E2E` Path, description, progress (slider in steps of 10 on a step with no children), quiet
  warning, child steps, deadline, priority, notes, links (add `https://` if missing), reason, main button.
  *Done when:* every field saves and parent progress updates.
- [x] **T11 Tree screen, drawing.** `E2E` Cards, connecting lines with progress, stalled style, reason above the goal,
  bottom panel for the selected card (goal: add sub-goal, edit, export; step: done, add step, details).
  *Done when:* the sample trees match the design.
- [ ] **T12 Tree screen, gestures.** `E2E` Drag, pinch zoom (0.3 to 1.6), fold one or all, fit, mini map when zoomed,
  grow down or sideways, "quiet branches" button that cycles through them.
  *Done when:* all work on a real phone, in both reading directions.
  Built and passing on the emulator, with a simulated two-finger pinch. Not yet tried on a real phone.

### M4 Firebase and accounts (needs U1)
- [x] **T13 Firebase setup.** Configure the app, local emulator, security rules.
  *Done when:* rule tests show one user cannot read or write another's data.
- [x] **T14 Firestore data source.** `E2E` Same interface as the mock. Offline changes sync later.
  *Done when:* changes made in airplane mode appear on a second device after reconnecting.
- [x] **T15 Email sign-in.** `E2E` Sign in, create account, error messages, language button, "Forgot password?", stay signed in.
  *Done when:* a signed-out user cannot reach the app.
- [x] **T16 Google sign-in.** `E2E` Apple sign-in waits for iOS.
  *Done when:* Google signs in on a real device.
- [x] **T17 Account screen.** `E2E` Name, email, password reset link, connect and disconnect providers (never the last
  one), "Sync across devices" switch, sign out (warn if changes are unsent), delete account with all its data
  (asks to sign in again, as does changing email).
  *Done when:* after deletion, neither the account nor its data exists in Firebase.

### M5 Settings and reminders
- [x] **T18 Settings.** `E2E` Light, Dark, Black, Auto; six colors plus your own (hue, lightness, color code); tree
  direction; 12 or 24 hour clock; date order (English); digit style (Arabic).
  *Done when:* choices apply at once and survive a restart.
- [x] **T19 Language screen.** `E2E` "Same as phone" plus four languages, with a sample date and time.
  *Done when:* changing it updates every screen; the user's own words stay unchanged.
- [ ] **T20 Reminders.** `E2E` Preview card; per goal: on/off, every day / weekdays / every Sunday, time; include my
  reason and a quote; master notification switch.
  *Done when:* a reminder fires on time with the app closed and after a phone restart.
  Built. It fired on time with the app closed on the emulator, and the alarms came back by themselves after a
  reinstall, which runs the same restore as a restart. A real restart is not yet tried.
- [x] **T21 Quiet branch alert.** `E2E` Local notification when a branch reaches 14 quiet days. Hide "Weekly look
  back" and "Monthly email summary" until phase 2.
  *Done when:* a test shows activity reschedules the alert.

### M6 Mermaid files
- [x] **T22 Read and write Mermaid.** Port `parseMmd` and `writeMmd`: flowcharts, mind maps, Markdown blocks,
  done marks, links, details kept in comments; turn loops and double parents into a tree and report it.
  *Done when:* export then import gives the same tree, and tests cover each input form.
- [x] **T23 Import and review.** `E2E` Choose a file or paste; review goals (keep separate or join as one), mark done
  steps, list what changed. Limits: 500 KB, 400 steps. The review screen accepts text from any source, because
  "Notes to tree" (P08) reuses it.
  *Done when:* the design's example imports correctly.
- [x] **T24 Export.** `E2E` All goals or one; with or without progress and details; preview, copy, save file.
  *Done when:* the saved file renders in a Mermaid viewer.

### M7 Release
- [ ] **T25 Polish.** `E2E` Black theme, right to left, large text, screen readers, reduced motion, 48 px touch targets.
  Known: in Arabic, a goal's English reason shows its full stop on the wrong side (seen on the reminder preview).
  *Done when:* every screen is checked against this list.
- [ ] **T26 Branding.** `E2E` App name, icon and splash from the Logo board.
  Built and checked on an Android 9 emulator. Android 12 and later, and iOS, have not been run.
  *Done when:* they show correctly on a real device.
- [ ] **T27 Store readiness.** `E2E` Release signing (not debug keys), App Check, privacy policy and account deletion
  links (needs U3).
  *Done when:* a signed release build installs and passes a full run-through.
  *Status:* release signing is set up. Every merge into `main` publishes a GitHub release with signed APKs
  (`.github/workflows/release.yml`).

---

## Phase 2 tasks (start only after phase 1 ships)

- [ ] **P01 Server setup.** Cloud Functions, AI provider, limits enforced on the server.
  *Done when:* the app holds no AI key and a user cannot exceed a limit.
- [ ] **P02 GoalTree Plus.** `E2E` Plus screen, purchase, 7-day trial, restore, Settings card. $4.99 a month or $39.99 a year.
  *Done when:* a sandbox purchase unlocks Plus and cancellation removes it.
- [ ] **P03 AI consent.** `E2E` Consent screen, "Use AI on my goals" switch, "What AI can see".
  *Done when:* nothing is sent before consent or after turning it off.
- [ ] **P04 Divide with AI.** `E2E` Questions, waiting state, pick suggestions, add them. 3 free, then Plus.
  *Done when:* only ticked suggestions are added.
- [ ] **P05 Unstick a branch.** `E2E` Reason, then a small step, a later date, pause or delete. Includes resume.
  *Done when:* each of the four reasons leads to its action.
- [ ] **P06 Weekly review.** `E2E` Summary, up to 3 focus steps, quiet list, "This week" on Goals, weekly notification.
  *Done when:* chosen focus steps replace "Up next".
- [ ] **P07 Reality check.** `E2E` Estimated hours against the deadline; more time, pause a step or move the date.
  *Done when:* fits, tight and won't-fit cases each show correctly.
- [ ] **P08 Notes to tree.** `E2E` Type, voice or photo; editable text; result opens the T23 review screen.
  *Done when:* all three inputs produce a reviewable tree.
- [ ] **P09 Monthly email summary.** Scheduled function and email service.
  *Done when:* an opted-in user receives it and can turn it off.

---

## Reference

### Data model (proposed)
`users/{uid}/nodes/{nodeId}`. A goal is a node with no parent.

| Field | Type | Notes |
|---|---|---|
| `parentId` | string or null | |
| `title` | string | required |
| `progress` | int 0–100 | used only on nodes without children |
| `lastActivityAt` | timestamp | quiet days come from this |
| `createdAt` | timestamp | order of siblings |
| `deadline` | `yyyy-MM-dd` or null | date only, no time zone |
| `priority` | low / medium / high | default medium |
| `description`, `notes`, `why` | string | `why` on goals |
| `links` | list of {label, url} | |
| `paused` | bool | set in phase 2 |
| `reminder` | {enabled, frequency, time} | goals only |

Appearance and language settings are stored on the phone, so they work before sign-in.

### Rules
- **Quiet days** count calendar days on the phone, not spans of 24 hours.
- **Progress** of a node is the average of all its lowest-level steps.
- **Done** means all its lowest-level steps are at 100.
- **Mark done** sets all of them to 100; **mark not done** sets all to 0 (Undo restores).
- **Quiet days** are the days since the latest activity anywhere in the branch.
- **Stalled:** not paused, not done, quiet 14 days or more, and it is a goal, a direct child of a goal, or has children.
- **Up next:** for each goal, the first step partly done; otherwise the first step not done. Paused steps are skipped.
- **Goal card warning:** the goal if stalled, otherwise its first stalled direct child.
- **New goal reminder:** on, every day, 09:00. **Imported goal:** off.
- **Weekdays** are Monday to Friday. Finished and paused goals are not reminded of.
- **Quiet alert:** at 10:00 on the day a branch reaches 14 quiet days. A branch above it that gets there the same
  day speaks for it. A branch that is already quiet gets no alert.

### Plus and AI rules (phase 2)
- Free: 3 AI divisions. Plus: 100 AI requests a month, and all AI features.
- Order of checks: Plus or free allowance, then consent, then the feature.
- Sent only on request: titles, reasons, deadlines, progress, quiet time, answers, and notes, voice or photos
  given to "Notes to tree". Never sent: saved step notes and links, name, email, account.

## Design versions
| Date | claude.ai version | Change |
|---|---|---|
| 2026-12-31 | `1798747234-2f8f` | Current. Added Reality check and Notes to tree. |

## Log
| Date | Task | Note |
|---|---|---|
| 2026-12-31 | — | Spec written. Scaffold committed on `rebuild`. |
| 2026-12-31 | T02–T04 | Done. Tests and release build pass; checked on an Android 9 emulator in light, dark and Arabic. |
| 2026-12-31 | T04 | Imports come from `material_ui`. `easy_localization` still uses the old Material, so only its own delegate is used. |
| 2026-12-31 | T05–T07 | Done. Sample data, tree rules and layout match the design's own code (`test/fixtures/design_tree.json`). |
| 2026-12-31 | T08–T12 | Built on sample data kept in memory, so changes are lost when the app restarts. Checked on the emulator (`integration_test/`). |
| 2026-12-31 | T08–T12 | Icons are Material's, not the design's drawn ones. Export and everything AI or Plus is hidden. |
| 2026-12-31 | T08 | The app now starts in the light theme, as the design does, instead of following the phone. |
| 2027-01-01 | T26 | Icon and a yellow launch screen, the same in light and dark. Redraw the PNGs with `flutter test tool/app_icons.dart`. |
| 2026-12-31 | T14 | Note: a Firestore write completes only when the server has it, so do not await it in `NodeDataSource`. |
| 2027-01-01 | T13 | Done. The rules are not deployed yet: the project has no Firestore database, and its location cannot be changed once chosen. |
| 2027-01-01 | T14, T15, T17 | Built and checked on the emulator against the local Firebase emulators (`integration_test/account_sync_test.dart`). T14 and T17 still need the real database. |
| 2027-01-01 | T14, T17 | "Offline" was checked with the app's sync switch, not airplane mode, and the second device was a direct write to the server. Changing email and connecting Google have no device check. |
| 2027-01-01 | T16 | The account picker opens on the emulator. No account was chosen, so signing in is not checked. |
| 2027-01-01 | T19 | Built with T15, for the language button on the sign-in screen. |
| 2027-01-01 | — | Release builds need JDK 21: Android lint crashes on 17 once the Firebase plugins are in. CI now sets 21. |
| 2027-01-01 | — | To run on the local emulators: start them, `adb reverse` ports 8080 and 9099, then `flutter run -t tool/main_emulators.dart` (debug only). |
| 2027-01-01 | T13 | Firestore database created in `europe-west3` (cannot be changed) and `firestore.rules` published. Anonymous read and write are refused. |
| 2027-01-01 | T14, T17 | Checked on the real project with a throwaway account and a second Firebase client. Deleting removed the goals and the account. |
| 2027-01-01 | T14 | Left to try: airplane mode on a phone, then look on a second device. So far "offline" was the sync switch. |
| 2027-01-01 | T16 | Accepted by the owner, who signed in with Google on the emulator. Not yet tried on a real phone. |
| 2027-01-01 | T14 | Accepted by the owner without the airplane-mode try; queued changes were checked with the sync switch. |
| 2027-01-01 | T01 | CI passed on pull request 11 (18 minutes). |
| 2027-01-01 | T18 | Done. The Account row and Mermaid rows are as before: Mermaid arrives with M6. |
| 2027-01-01 | T20, T21 | Reminders are on the minute only where the phone allows exact alarms. Android 14 and later do not by default, so they may be a few minutes late there. |
| 2027-01-01 | T20, T21 | To check a reminder with the app closed: `flutter build apk --release -t tool/main_reminder_check.dart`, install, open, close. |
| 2027-01-01 | T21 | The alert was seen waiting on the phone for its date, not seen arriving: that takes 14 days. Tests show activity moves it. |
| 2027-01-01 | T20 | The notifications plugin needs compile SDK 37 and core library desugaring. |
| 2027-01-01 | T27 | Release key made; its fingerprints are in Firebase. Release builds use it when `android/key.properties` exists (never committed), else the debug key. |
| 2027-01-01 | T27 | CI reads the key from the `RELEASE_KEYSTORE_BASE64` and `RELEASE_KEYSTORE_PASSWORD` secrets. A release is named after the version in `pubspec.yaml` and the run number. |
| 2027-01-01 | T22 | Titles are limited to 140 characters, in the app too, so an export always comes back whole. Reading is checked against the design's own parser for 15 inputs (`test/fixtures/design_mermaid.json`). |
| 2027-01-01 | T22, T24 | The writer escapes more than the design, so titles with done marks, percentages, Markdown, icon names or `$$` read back and draw as written. |
| 2027-01-01 | T23 | Imported goals start with their reminder off, and an import can be undone. The file screen offers every file type, as Android knows none for `.mmd`. |
| 2027-01-01 | T23, T24 | Saving and opening a file were run through Android 9's own screens. Newer Android versions and iOS have not been tried. |
| 2027-01-01 | T24 | The file saved on the emulator and an export of awkward titles were drawn with Mermaid 11.17.2: every box, line and title as in the app. |
