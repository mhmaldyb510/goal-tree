# GoalTree rebuild: spec and task tracker

**Current task:** none. Waiting for the go-ahead on T01.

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
| M1 Foundation | T01–T04 | 0 / 4 |
| M2 Data and logic | T05–T07 | 0 / 3 |
| M3 Main screens (mock data) | T08–T12 | 0 / 5 |
| M4 Firebase and accounts | T13–T17 | 0 / 5 |
| M5 Settings and reminders | T18–T21 | 0 / 4 |
| M6 Mermaid files | T22–T24 | 0 / 3 |
| M7 Release | T25–T27 | 0 / 3 |
| Phase 2 (paid and server features) | P01–P09 | 0 / 9 |

## Decisions made
- Same repository, fresh Flutter scaffold, on branch `rebuild`.
- Firebase Auth and Cloud Firestore. Firestore is the only database. No ObjectBox, no Retrofit, no own server.
- Sign-in is required. No guest mode in this phase.
- **Phase 1** is everything that is free. **Phase 2** is GoalTree Plus, AI and anything needing server code.
- Phase 1 hides every AI and Plus element.

## Open questions

| # | Question | Suggested answer | Needed by |
|---|---|---|---|
| Q1 | The sign-in screen has no "Forgot password?". A locked-out user cannot get back in. | Add the link. | T15 |
| Q2 | The design has a language picker; `AGENTS.md` says follow the phone language. | Keep the picker, default "Same as phone", update `AGENTS.md`. | T03 |
| Q3 | Is iOS part of phase 1? It needs a Mac or a cloud build, and a paid Apple Developer account. | Android first. | T16 |
| Q4 | Should paused steps still appear in "Up next" and count toward progress? (Design: both.) | Hide from "Up next", keep counting. | T06 |
| Q5 | Changing email or deleting the account can require signing in again. The design has no prompt for it. | Add a small password / provider dialog. | T17 |
| Q6 | What happens on sign-out while sync is off and changes are unsent? | Warn first. | T17 |
| Q7 | Consent says goals "aren't kept after the answer". Gemini's paid API logs them for a while to detect abuse. | Change the wording, or use Vertex AI with zero data retention. | P03 |
| Q8 | Consent lists "notes" both as sent (notes to tree) and never sent (step notes). | Say "Notes and links saved on your steps". | P03 |
| Q9 | In the design, voice transcription, photo reading and the weekly review use no AI requests. All cost money. | Count them, or limit size and frequency. | P01 |

## Your tasks (only you can do these)

| # | Task | Before |
|---|---|---|
| U1 | Create the Firebase project; enable Email/Password, Google and Apple sign-in and Firestore. | T13 |
| U2 | If iOS: Apple Developer account and a Mac or cloud build. | T16 |
| U3 | Play Console account, privacy policy page, account deletion request page. | T27 |
| U4 | Phase 2: Blaze plan, AI provider account, RevenueCat, store subscription products. | P01 |

## Rules for every task
`AGENTS.md` applies. In short: data + presentation layers (no domain layer), Cubits with sealed states, one
widget per file and under 150 lines, colors in `lib/core/utils/app_colors.dart`, text styles in
`app_styles.dart`, all text in translation files, mock data source first, packages added with
`flutter pub add`, no AI attribution in commits.

**A task is done when** its own check passes, `flutter analyze` is clean, `flutter test` passes, and its
screens look right in light, dark and Arabic (right to left).

---

## Phase 1 tasks

### M1 Foundation
- [ ] **T01 Project setup.** Remove the counter app. Create `lib/core/` and `lib/features/<feature>/{data,presentation}`.
  Add base packages. Create `localization_generator.bat`. Add `flutter test` to CI.
  *Done when:* the app opens to an empty shell and CI passes on a pull request.
- [ ] **T02 Theme.** Light, dark and black palettes generated from one chosen color (port `shades()` from the
  design). Fonts: Archivo Black and Alexandria for headings, JetBrains Mono for Mermaid text, system font for body.
  *Done when:* a test shows button and link text reach 4.5:1 contrast for all six colors in all three modes.
- [ ] **T03 Translations.** Extract English, Arabic, Spanish and French from the design, including plural forms
  and the three proverbs. Generate `LocaleKeys`.
  *Done when:* a test shows all four files have the same keys.
- [ ] **T04 App shell.** Routing, the three tabs (Goals, Reminders, Settings), right-to-left support, and the
  message bar with **Undo** (6 seconds).
  *Done when:* switching to Arabic mirrors the layout.

### M2 Data and logic (no Firebase needed)
- [ ] **T05 Node model and mock data.** Model, data source interface, repository and a mock source seeded with
  the design's three sample goals, with loading, empty and error cases.
  *Done when:* repository tests pass against the mock.
- [ ] **T06 Tree rules.** Progress, done, counts, quiet days, stalled and "Up next" (see [Rules](#rules)).
  *Done when:* each rule has unit tests.
- [ ] **T07 Tree layout.** Port `layout()` and `curve()`: downward, sideways, right to left, folded branches.
  Used by the tree screen and the small tree drawings.
  *Done when:* tests show no two cards overlap for the sample trees in each direction.

### M3 Main screens (mock data)
- [ ] **T08 Goals screen.** Theme toggle; large card for the first goal (tree drawing, reason, progress, quiet
  badge); other goals; empty state; "Up next" with checkboxes; quote with refresh; "Name a new goal" bar.
  *Done when:* it matches the design with 0, 1 and 3+ goals.
- [ ] **T09 Goal and step form.** New goal, add step, edit, delete. Title required; reason on goals only;
  description and deadline optional; priority defaults to Medium. Delete removes all children, with Undo.
  *Done when:* create, edit, delete and undo work.
- [ ] **T10 Step details.** Path, description, progress (slider in steps of 10 on a step with no children), quiet
  warning, child steps, deadline, priority, notes, links (add `https://` if missing), reason, main button.
  *Done when:* every field saves and parent progress updates.
- [ ] **T11 Tree screen, drawing.** Cards, connecting lines with progress, stalled style, reason above the goal,
  bottom panel for the selected card (goal: add sub-goal, edit, export; step: done, add step, details).
  *Done when:* the sample trees match the design.
- [ ] **T12 Tree screen, gestures.** Drag, pinch zoom (0.3 to 1.6), fold one or all, fit, mini map when zoomed,
  grow down or sideways, "quiet branches" button that cycles through them.
  *Done when:* all work on a real phone, in both reading directions.

### M4 Firebase and accounts (needs U1)
- [ ] **T13 Firebase setup.** Configure the app, local emulator, security rules.
  *Done when:* rule tests show one user cannot read or write another's data.
- [ ] **T14 Firestore data source.** Same interface as the mock. Offline changes sync later.
  *Done when:* changes made in airplane mode appear on a second device after reconnecting.
- [ ] **T15 Email sign-in.** Sign in, create account, error messages, language button, stay signed in.
  *Done when:* a signed-out user cannot reach the app.
- [ ] **T16 Google and Apple sign-in.** (Apple follows Q3.)
  *Done when:* each provider signs in on a real device.
- [ ] **T17 Account screen.** Name, email, password reset link, connect and disconnect providers (never the last
  one), "Sync across devices" switch, sign out, delete account with all its data.
  *Done when:* after deletion, neither the account nor its data exists in Firebase.

### M5 Settings and reminders
- [ ] **T18 Settings.** Light, Dark, Black, Auto; six colors plus your own (hue, lightness, color code); tree
  direction; 12 or 24 hour clock; date order (English); digit style (Arabic).
  *Done when:* choices apply at once and survive a restart.
- [ ] **T19 Language screen.** "Same as phone" plus four languages, with a sample date and time.
  *Done when:* changing it updates every screen; the user's own words stay unchanged.
- [ ] **T20 Reminders.** Preview card; per goal: on/off, every day / weekdays / every Sunday, time; include my
  reason and a quote; master notification switch.
  *Done when:* a reminder fires on time with the app closed and after a phone restart.
- [ ] **T21 Quiet branch alert.** Local notification when a branch reaches 14 quiet days. Hide "Weekly look
  back" and "Monthly email summary" until phase 2.
  *Done when:* a test shows activity reschedules the alert.

### M6 Mermaid files
- [ ] **T22 Read and write Mermaid.** Port `parseMmd` and `writeMmd`: flowcharts, mind maps, Markdown blocks,
  done marks, links, details kept in comments; turn loops and double parents into a tree and report it.
  *Done when:* export then import gives the same tree, and tests cover each input form.
- [ ] **T23 Import and review.** Choose a file or paste; review goals (keep separate or join as one), mark done
  steps, list what changed. Limits: 500 KB, 400 steps. The review screen accepts text from any source, because
  "Notes to tree" (P08) reuses it.
  *Done when:* the design's example imports correctly.
- [ ] **T24 Export.** All goals or one; with or without progress and details; preview, copy, save file.
  *Done when:* the saved file renders in a Mermaid viewer.

### M7 Release
- [ ] **T25 Polish.** Black theme, right to left, large text, screen readers, reduced motion, 48 px touch targets.
  *Done when:* every screen is checked against this list.
- [ ] **T26 Branding.** App name, icon and splash from the Logo board.
  *Done when:* they show correctly on a real device.
- [ ] **T27 Store readiness.** Release signing (not debug keys), App Check, privacy policy and account deletion
  links (needs U3).
  *Done when:* a signed release build installs and passes a full run-through.

---

## Phase 2 tasks (start only after phase 1 ships)

- [ ] **P01 Server setup.** Cloud Functions, AI provider, limits enforced on the server.
  *Done when:* the app holds no AI key and a user cannot exceed a limit.
- [ ] **P02 GoalTree Plus.** Plus screen, purchase, 7-day trial, restore, Settings card. $4.99 a month or $39.99 a year.
  *Done when:* a sandbox purchase unlocks Plus and cancellation removes it.
- [ ] **P03 AI consent.** Consent screen, "Use AI on my goals" switch, "What AI can see".
  *Done when:* nothing is sent before consent or after turning it off.
- [ ] **P04 Divide with AI.** Questions, waiting state, pick suggestions, add them. 3 free, then Plus.
  *Done when:* only ticked suggestions are added.
- [ ] **P05 Unstick a branch.** Reason, then a small step, a later date, pause or delete. Includes resume.
  *Done when:* each of the four reasons leads to its action.
- [ ] **P06 Weekly review.** Summary, up to 3 focus steps, quiet list, "This week" on Goals, weekly notification.
  *Done when:* chosen focus steps replace "Up next".
- [ ] **P07 Reality check.** Estimated hours against the deadline; more time, pause a step or move the date.
  *Done when:* fits, tight and won't-fit cases each show correctly.
- [ ] **P08 Notes to tree.** Type, voice or photo; editable text; result opens the T23 review screen.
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
- **Progress** of a node is the average of all its lowest-level steps.
- **Done** means all its lowest-level steps are at 100.
- **Mark done** sets all of them to 100; **mark not done** sets all to 0 (Undo restores).
- **Quiet days** are the days since the latest activity anywhere in the branch.
- **Stalled:** not paused, not done, quiet 14 days or more, and it is a goal, a direct child of a goal, or has children.
- **Up next:** for each goal, the first step partly done; otherwise the first step not done.
- **Goal card warning:** the goal if stalled, otherwise its first stalled direct child.
- **New goal reminder:** on, every day, 09:00. **Imported goal:** off.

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
