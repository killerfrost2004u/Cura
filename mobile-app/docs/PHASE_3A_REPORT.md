# CURA Phase 3A implementation report

20 December 2026 · `feature/phase-3` · baseline `4880fec` · Flutter project `D:\CURA-GitHub\mobile-app`

## Delivered scope and design audit

The original architecture blueprint and master prompt place all three screens in ADHD Support. References below are relative to the read-only Figma Make export at `D:\CURA-Workspace\src`.

| ID and route | Original implementation | Flutter result |
|---|---|---|
| `current` at `/home` in ADHD | `app/cura/Work.tsx` FocusScreens, line 145 | Centered violet one-thing badge and clock tile, first unfinished task in stored order, multiline steps or reassuring text, Start/Pause, Complete, caught-up state and separate mint progress panel. Start/Pause changes only the session's active task flag. The existing Choose a mode action remains below the panels for compatibility. |
| `planner` at `/planner` | `Work.tsx` Items with tasks, lines 10–51 | Count and Add, rounded violet bell cards with title, estimate, priority or category, status and steps, Complete/Undo and Edit. The scrolling sheet supports save and delete, trimmed title validation, Personal/Medication/Wellness, Standard/High, 1–240 whole minutes including Arabic-Indic digits, default 25, and the original bilingual three-step sample. Stored local date and optional time sort cards without exposing date controls. |
| `brain` at `/brain` | `Work.tsx` FocusScreens, line 147 | Multiline capture, whitespace validation, newest-first cards, original bilingual “Plan a quiet afternoon” sample and conversion to an open Personal task with standard priority, 25 minutes, today's local date and no time. Only successful capture clears the submitted text. Successful conversion opens the planner if the user is still on Brain Dump. |

`app/CuraApp.tsx`, `app/cura/catalog.ts` and `model.ts` supplied navigation, record order and seeds. `palette.ts`, `styles/cura.css`, `presentation.css` and `fonts.css` supplied the visual reference. Flutter reuses CURA's locale-aware Inter and IBM Plex Sans Arabic themes, gradient buttons, badges, icon tiles and option controls. ADHD uses violet identity, mint functional indicators, 18 dp panels, 16 dp padding and 12 dp section gaps. Flutter uses corresponding built-in icons and native controls. This is a source comparison and widget verification. Pixel equivalence on devices is unverified.

## Architecture and isolation

- GetIt registers the secure source, bilingual seed source, repository, task actions and session-scoped Cubit factory. The domain owns task, thought, ordering and completion rules. The model serializes an immutable workspace. The Cubit rejects overlapping submissions and publishes confirmed changes only.
- A single secure value, `cura.local.adhd.v1`, contains separate records for `demo.<normalized email>` or `live.<user ID>`. The existing planner namespace, reminder counts, schedule, notifications, chat and dashboard data are independent. No task or thought content goes to preferences or logs.
- The source queues the complete read, transform and write. Conversion consumes a stable thought ID and creates its task in one replacement value. A failed write leaves the displayed thought available for retry. Tests exercise failed writes and stale duplicates. Platform crash durability requires device testing.
- Missing records seed “Plan the week ahead” and “Organize desk” once, with their original Arabic titles and 25/15 minute estimates. Empty records persist. Invalid data triggers a recoverable error. If the secure storage plugin is missing on read, the app warns that changes are temporary and uses memory.
- The shell keys providers by account and session generation. Work checks session validity, current account, mode, privacy and disposal before queued work, after reads, before writes and before publishing results. A native write already dispatched cannot be recalled. It remains associated with its originating account.

## Navigation and accessibility

The shared mode-aware home selects Current Task for ADHD. The shell uses the active URI for pushed destinations and observes mode changes to keep providers aligned with routes. Protected planner and brain links pass through the existing authentication, privacy and mode selection flow. Other modes redirect to home. The standard bar shows Current task, Plan, Timer and More. Simplified navigation keeps Current task, Plan and More. More includes Brain Dump and the existing unavailable Timer shortcut.

English and Arabic ARBs and checked-in localization classes cover labels, errors, samples and status. Task progress and failures use live semantics. Controls wrap, the editor stacks selectors as space narrows and its scroll viewport accommodates keyboard insets. Existing motion, contrast and target settings remain available.

## Verification

| Command | Final result |
|---|---|
| `flutter analyze --no-pub` | Exit 0, no issues |
| `flutter test --no-pub --reporter expanded` | Exit 0, 96 passed, 0 failed |
| `git diff --check` | Exit 0, no whitespace errors. Git printed Windows LF to CRLF conversion warnings. |

The original 73 tests are unchanged. The 13 new domain, Cubit and repository tests cover validation, ordering, seeding, empty restoration, CRUD, running-task deletion, undo, duplicates, conversion rollback and retry, overlapping accounts, corrupt data and cancellation. Ten widget tests cover navigation, privacy and mode redirect restoration, editor CRUD, failures and retries, conversion, runtime language changes, English light and Arabic dark layouts. The Arabic test uses 360 × 800 at 180% text with high contrast, reduced motion, enlarged targets and simplified navigation. The keyboard test uses 320 × 640 with 240 pixels of simulated bottom inset.

Earlier test runs identified incorrect active-route tracking, a provider mismatch, the missing mode-switch shortcut and a keyboard visibility problem. The final run includes those fixes.

## Limitations and device checks

- Voice sample inserts text only. Breakdown inserts predefined steps. No microphone, AI, TTS, external commands, alarm scheduling, hardware, backend, new permissions, package or build configuration changes. Timer, focus levels, mood and daily progress remain deferred to Phase 3B. No APK, commit, push or merge.
- Automated tests use Flutter's test secure store and controlled failures. Physical-device testing for Phase 2A, 2B and 3A remains outstanding. This version reads and writes a whole secure collection, so large histories still need device performance checks.
- On Android with fictional records, verify relaunch after create, conversion and deleting all tasks. Switch between accounts A and B, change modes and sign out during saves. Confirm no ADHD content appears in reminders, schedule, notifications or chat.
- Check TalkBack order, progress announcements, Arabic keyboard entry, sheet scrolling, long multiline content, enlarged targets, high contrast, reduced motion, simplified navigation and both themes. Confirm that the sample requests no permission and task start launches no timer.

## Complete file inventory

Paths are relative to `mobile-app`.

### Added

- `lib/features/adhd/data/datasources/local_adhd_source.dart`
- `lib/features/adhd/data/models/adhd_workspace_model.dart`
- `lib/features/adhd/data/repositories/local_adhd_repository.dart`
- `lib/features/adhd/domain/entities/adhd_workspace.dart`
- `lib/features/adhd/domain/repositories/adhd_repository.dart`
- `lib/features/adhd/domain/usecases/manage_adhd.dart`
- `lib/features/adhd/presentation/cubit/adhd_cubit.dart`
- `lib/features/adhd/presentation/screens/brain_dump_screen.dart`
- `lib/features/adhd/presentation/screens/current_task_screen.dart`
- `lib/features/adhd/presentation/screens/task_planner_screen.dart`
- `lib/features/adhd/presentation/widgets/adhd_page.dart`
- `lib/features/adhd/presentation/widgets/task_editor.dart`
- `test/features/adhd/adhd_test.dart`
- `test/features/adhd/adhd_widget_test.dart`
- `docs/PHASE_3A_REPORT.md`

### Modified

- `lib/core/di/injection_container.dart`
- `lib/core/router/app_router.dart`
- `lib/core/router/bottom_navigation_handler.dart`
- `lib/core/router/route_names.dart`
- `lib/core/widgets/app_shell.dart`
- `lib/core/widgets/cura_bottom_nav_bar.dart`
- `lib/core/widgets/normal_page.dart`
- `lib/features/home/presentation/screens/home_screen.dart`
- `lib/l10n/app_ar.arb`
- `lib/l10n/app_en.arb`
- `lib/l10n/app_localizations.dart`
- `lib/l10n/app_localizations_ar.dart`
- `lib/l10n/app_localizations_en.dart`
