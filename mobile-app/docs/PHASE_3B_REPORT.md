# CURA Phase 3B implementation report

20 December 2026 · `feature/phase-3b` · baseline `6992cdb` · `D:\CURA-GitHub\mobile-app`

## Delivered screens and original design audit

I reviewed the Phase 3A report and implementation, the read-only blueprint at `D:\CURA-Workspace\cura_flutter\docs\ARCHITECTURE_BLUEPRINT.md` and the Figma Make export under `D:\CURA-Workspace\src`. The paths below refer to that export.

| Screen | Source | Flutter behavior |
| --- | --- | --- |
| Focus timer · `/timer` | `app/cura/Work.tsx` 117–137, `styles/cura.css` timer dial, `model.ts` deadline logic | Three wrapping mode buttons, centered 220 dp dial with 8 dp mint remaining arc, LTR tabular MM:SS, Start/Pause/Resume and Reset, focus-only slider, ambient availability message and completed session count. The muted speaker and explicit unavailable text replace the prototype playback checkbox. |
| Focus levels · `/focus` | `Work.tsx` 148–150, `app/cura/model.ts` checkLabels | Light, Steady and Deep. Optional multiline notes, personal reflection disclaimer, Save check-in and recent records. |
| Mood check-in · `/mood` | Same shared form and label source | Struggling, Low, Okay, Good and Great. Separate mood history and optional notes. No clinical interpretation, scoring, advice, editing or deletion. |
| Daily progress · `/progress` | `Work.tsx` 146 | Two metric cards, mint task bar, completed sessions and original rest reminder. The period, task denominator and rounded percentage are explicit. |

The screens reuse CURA mode headers, panel borders, spacing, gradient actions, violet ADHD identity, Inter and IBM Plex Sans Arabic. Buttons wrap with selected semantics and check marks. The dial exposes one readable value without a per-second live region. Timer state changes have a separate live label. The dial has no animation dependency. Text and selection survive runtime language changes. The original source and automated layouts were checked. Pixel fidelity and actual screen-reader output still need device verification.

## Architecture and storage

The blueprint assigns the timer and session history to `features/focus`, both reflection screens to `features/mood_tracking` and progress to `features/adhd`. Each new feature has domain types, a repository contract, a use case with an injectable clock, a local repository and codec, and a Cubit. GetIt registers the repositories and actions as lazy singletons and the Cubits as factories. The shell scopes providers to mode, account and session generation. Daily Progress observes the existing ADHD workspace and the timer session count directly. It stores no duplicate statistics.

The reusable secure collection source serializes each namespace's entire read, validation, transformation and replacement. Phase 3A retains its schema, key and missing-plugin fallback. Normal planner data is unchanged. The two new stores require secure storage. They partition records by normalized demo email or live user ID. Missing accounts initialize independently. Empty collections remain empty. Parsing or write failures produce localized feedback without reseeding malformed data. Session, mode, privacy, account and disposal checks guard queued work and result publication. A native write already dispatched cannot be recalled and remains scoped to its originating account.

### Timer lifecycle

- `cura.local.focus.v1` saves mode, focus minutes, interval ID, pause state, remaining milliseconds, absolute epoch deadline and a map from completed focus IDs to deadline timestamps.
- Defaults are 25, 5 and 15 minutes. Focus accepts whole minutes from 1 through 90. Break lengths are fixed. The slider previews while dragging and commits on release. Selecting a mode or changing duration resets to stopped. Starting a task has no timer side effects.
- The timer calculates remaining time from the deadline and rounds up for display. One cancellable callback targets the next second boundary. Background transitions stop callbacks. Resume recalculates elapsed time, and shell restoration checks the saved deadline. Paused intervals keep their exact remaining time and ID, including an immediate pause.
- Reconciliation clears the deadline and records a completed focus interval in the same secure replacement. Repeated reconciliation reads the completed state. Breaks add no history. A late pause cannot restart an expired interval. A new interval requires explicit action. Retry reloads the persisted snapshot after failure.
- No service, alarms, scheduled notifications or background alerts. Changes to the device wall clock can affect absolute deadlines.

### Personal records

`cura.local.checkins.v1` stores kind, validated option index, trimmed note and epoch microseconds. The shared form requires a selection, retains drafts on failed saves and clears only after confirmation. Histories filter by kind and sort newest first with insertion order for ties. Local time, date and option labels follow the current locale. Notes remain in secure storage and are never sent to preferences or logs.

### Progress calculation

All time covers every currently saved ADHD task and all completed focus sessions for the account, including sessions from Normal mode. Task completion is the number with a completion timestamp divided by the current task count. Zero tasks gives 0%. Undo and deletion update the numerator and denominator from the confirmed workspace. There is no midnight reset. Phase 3A task dates and completion timestamps and the new focus completion timestamps remain available for later reporting.

## Navigation and guards

The navigation order follows `app/cura/catalog.ts` line 76. Standard navigation shows Current task, Plan, Timer and More. Simplified navigation shows Current task, Plan and More. The scrollable ADHD sheet includes Current task, Task planner, Timer, Daily progress, Focus levels, Mood check-in and Brain dump in that order. Normal favorites and Quick actions use the shared timer. Only Normal and ADHD can open it. The other three new routes require ADHD. The redirect and shell use the same mode predicate after authentication, privacy and mode checks. Safe internal restoration includes the new paths.

## Verification

| Command | Final result |
| --- | --- |
| `flutter analyze --no-pub` | Exit 0, no issues |
| `flutter test --no-pub --reporter expanded` | Exit 0, 114 passed, 0 failed, 0 skipped |
| `git diff --check` | Exit 0, no whitespace errors. Git printed Windows line-ending warnings. |

All 96 existing tests remain unchanged. Twelve new domain, storage and Cubit tests cover bounds, precise pause/resume, same-instant pause, deadline reset, mode switches, break exclusion, simultaneous restoration, failed writes, corrupt records, isolation, cancellation, option validation and ordering. Six widget cases cover navigation, Normal mode and guard behavior, both forms with failed saves and language switching, progress updates and Arabic dark simplified layouts with 180% text, high contrast, reduced motion, large targets and simulated keyboard insets. English cases use light mode. Flutter tests use the secure-storage test implementation and controlled failures.

Earlier analysis identified naming and brace lints, now fixed. Flutter localization generation requires a disabled project flag. The checked-in localization classes were updated directly from the ARBs without changing project configuration. Formatting wrote the files before a sandbox telemetry timestamp error. The final analyzer and tests ran with Flutter SDK cache access.

## Remaining integration and device checks

Real ambient sound remains an outstanding original roadmap requirement pending dependency and audio integration approval. Speech recognition and playback remain deferred. No packages, assets, permissions, build configuration, backend, hardware or AI integration changed. No APK, commit, push, merge or Phase 4 work.

On a physical device with fictional data, verify the following before release.

1. Lock and resume before and after expiry. Force-close and restore running and paused timers. Confirm exactly one focus record, no break credit and no automatic restart.
2. Switch accounts, modes and privacy settings during saves. Verify secure persistence across relaunch, empty histories, isolation and retry behavior. Check performance with large histories because each namespace is read and replaced as one value.
3. Check TalkBack selection, slider adjustments, countdown reading and completion feedback. Exercise English and Arabic keyboards, long notes, narrow screens, both themes, contrast, motion, enlarged targets and simplified navigation.
4. Recheck deferred earlier phases on device, including independent task start, conversion, undo, deletion and Normal shortcuts.

## Complete file inventory

Paths are relative to `mobile-app`.

### Added

- `docs/PHASE_3B_REPORT.md`
- `lib/core/services/secure_collection.dart`
- `lib/core/widgets/choice_buttons.dart`
- `lib/core/widgets/task_panel.dart`
- `lib/features/adhd/presentation/screens/progress_screen.dart`
- `lib/features/focus/data/local_focus_repository.dart`
- `lib/features/focus/domain/focus_timer.dart`
- `lib/features/focus/presentation/focus_cubit.dart`
- `lib/features/focus/presentation/timer_screen.dart`
- `lib/features/mood_tracking/data/local_check_repository.dart`
- `lib/features/mood_tracking/domain/check_ins.dart`
- `lib/features/mood_tracking/presentation/check_cubit.dart`
- `lib/features/mood_tracking/presentation/check_screen.dart`
- `test/features/phase_3b_test.dart`
- `test/features/phase_3b_widget_test.dart`

### Modified

- `lib/core/di/injection_container.dart`
- `lib/core/router/app_router.dart`
- `lib/core/router/bottom_navigation_handler.dart`
- `lib/core/router/route_names.dart`
- `lib/core/widgets/app_shell.dart`
- `lib/features/adhd/data/datasources/local_adhd_source.dart`
- `lib/features/adhd/presentation/widgets/adhd_page.dart`
- `lib/features/home/presentation/screens/quick_actions_screen.dart`
- `lib/l10n/app_ar.arb`
- `lib/l10n/app_en.arb`
- `lib/l10n/app_localizations.dart`
- `lib/l10n/app_localizations_ar.dart`
- `lib/l10n/app_localizations_en.dart`
