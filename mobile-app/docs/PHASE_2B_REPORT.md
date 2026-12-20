# CURA Phase 2B implementation report

20 December 2026 · Normal Mode · `feature/phase-2b` · baseline `31233d9`

**Flutter analysis found no issues. All 73 tests passed, including the 60 baseline tests and 13 new tests.** The three approved screens are implemented as local demos. Physical-device verification remains pending.

## Scope and design audit

The master implementation prompt and architecture blueprint under `D:\CURA-Workspace\cura_flutter\docs` define eight Phase 2 screens. Phase 2A delivered five. This change implements the remaining three under the approved simulation boundaries. The Figma Make sources were read only.

| Source under D:\CURA-Workspace\src | Flutter behavior |
| --- | --- |
| `app/cura/Work.tsx` Chat, line 73 | Scripted badge, empty conversation, new conversation, directional bubbles, schedule and voice sample prompts, composer and unavailable-service toggle. Blank and duplicate sends are blocked. The 650 ms mock keeps failed text for retry. Every reply reflects today's current incomplete reminders, excluding events and completed items. |
| `app/cura/Work.tsx` Voice, line 53 and `app/cura/ui.tsx` Orb and Wave | Centered 250 logical pixel orb, state badge, 21 waveform bars, sample transcript, Start demo, Stop, Mute and outcome selector. Listening lasts 2.2 seconds, thinking and speaking each last 1.4 seconds. Mute skips or ends speech. Error and offline allow another attempt. Stop cancels pending transitions and restores idle. |
| `app/cura/Work.tsx` Apps, line 103 | Localized search across names and descriptions, All, Media, Messaging and Utilities filters, empty results and five command cards. Spotify, WhatsApp and Maps report no command sent. Calendar opens the working Daily Schedule. CURA Mini explains that its preview is unavailable. |
| `app/CuraApp.tsx`, `app/cura/catalog.ts`, `Dashboard.tsx`, `model.ts` | Dashboard Talk to CURA, favorite tiles, Quick Actions, Voice and Chat navigation, and App Control in More. Simplified navigation moves Chat into More. Existing favorite ordering and planner data are retained. |
| `app/cura/presentation.ts`, `styles/cura.css`, `styles/fonts.css` | Existing theme tokens, mint Normal Mode accents, rounded panels, Inter and IBM Plex Sans Arabic. Idle and speaking breathe, listening pulses the rings, thinking rotates, success and error show distinct icons, and offline is desaturated. Reduced motion stops decorative movement while the demo progresses. |

The audit compared source structure, behavior and style declarations. Pixel-level equivalence on physical devices remains unverified. Flutter uses native controls and existing CURA styles. Narrow screens stack controls. Feedback appears beside the relevant command so users can see which action produced it. The hardware destination remains unavailable by approval. The Figma gallery and device frames are excluded.

## Architecture and data boundaries

- GoRouter protects `/chat`, `/voice` and `/apps` through the existing authenticated Normal Mode shell. The shell key includes account identity and session generation.
- GetIt registers stateless mock sources directly against domain repository contracts. The in-memory objects need no wire serialization or separate transport models. The mock implementations stay local even when authentication uses a remote service.
- `ChatCubit` is scoped to the Normal Mode shell. The chat history survives navigation inside that shell and is discarded when the shell is disposed. It is never saved to preferences, planner storage or a server. `SendChatMessage` produces a scripted exchange. `PlannerCubit` supplies the current local day and reminder count. English and Arabic ARB plural forms format the reply.
- `VoiceAssistantCubit` owns a cancellable timer and uses `AdvanceVoiceDemo` for scripted transitions. Start, stop, mute and reset are local Cubit operations. The shared status enum keeps the seven states consistent with `CuraOrb`. Animation controllers stay in the widgets.
- Both assistant Cubits observe session changes and reject stale completions after logout, account changes or disposal. Voice and App Control are route scoped.
- `AppControlCubit` combines `GetSupportedApps` and `PreviewAppCommand`. Only Calendar produces a functional internal destination. Search terms and results remain local.
- New screens use the existing adaptive shell, buttons and panel styling. Chat and screen titles use generated localizations. Voice and catalog copy also use the project's bilingual context helper. Live regions announce assistant and command feedback.

## Verification

| Command | Final result |
| --- | --- |
| `flutter analyze --no-pub` | Exit 0, no issues |
| `flutter test --no-pub --reporter expanded test/features/assistant` | Exit 0, 13 passed |
| `flutter test --no-pub --reporter expanded` | Exit 0, 73 passed, 0 failed |
| `git diff --check` | Exit 0, no whitespace errors |

Six Cubit and catalog tests cover validation, duplicate sends, retry, timing, all seven states, stop, mute, disposal, account switching, logout and command filtering. Seven widget tests cover planner updates, reset, navigation, voice controls, search and Calendar, simplified navigation, route guards, logout during processing, and motion changes. Arabic coverage uses 360 × 800, dark theme, 180% text, high contrast, reduced motion and a simulated keyboard inset. English coverage uses light theme. The earlier tests are unchanged.

The first full run identified test setup and scrolling issues. Creating and closing the Cubits inside the same simulated clock and scrolling the lazy More list resolved them. The final full run completed without warnings. Localization generation temporarily required Flutter's generate flag. The original manifest was restored. No dependency, lockfile, Android permission or build-tool changes remain.

## Limits and deferred integrations

No live AI, microphone, speech playback, external commands, app discovery, device transport or push delivery was added. The voice sample inserts text. The voice transcript and waveform are simulated. Native scheduled local notifications and real speech integration remain explicitly deferred. The existing Phase 2A foreground notification behavior is unchanged. No APK was built. No commit, push or merge was performed.

## Recommended physical-device checks

1. Use fictional demo accounts. Send a message, edit a reminder, check the reply count, and log out during processing. Verify a second account and a new session cannot see prior text.
2. Exercise all voice outcomes, mute during speech, stop mid-transition and retry. Confirm there is no microphone permission prompt, recording or audio playback.
3. Compare the three screens against Figma Make on phone and tablet. Test both themes, English and Arabic, mixed-direction messages, keyboard opening, rotation, large text and large targets.
4. Use TalkBack to verify status announcements, reading order, controls, simplified navigation and focus restoration. Check high contrast and stationary Orb and Wave under reduced motion.
5. Verify filters, disconnected command feedback, the CURA Mini limitation, and Calendar navigation to the existing schedule. Confirm no third-party application launches.

## File inventory

Paths are relative to `mobile-app`.

### Updated

- `lib/core/di/injection_container.dart`
- `lib/core/router/app_router.dart`
- `lib/core/router/bottom_navigation_handler.dart`
- `lib/core/router/route_names.dart`
- `lib/core/widgets/app_shell.dart`
- `lib/core/widgets/cura_orb.dart`
- `lib/features/home/presentation/screens/normal_dashboard.dart`
- `lib/features/home/presentation/screens/quick_actions_screen.dart`
- `lib/l10n/app_ar.arb`
- `lib/l10n/app_en.arb`
- `lib/l10n/app_localizations.dart`
- `lib/l10n/app_localizations_ar.dart`
- `lib/l10n/app_localizations_en.dart`

### Added

- `lib/core/constants/voice_assistant_status.dart`
- `lib/core/widgets/cura_wave.dart`
- `lib/core/widgets/normal_page.dart`
- `lib/features/ai_assistant/data/assistant_mock_data_source.dart`
- `lib/features/ai_assistant/domain/entities/assistant.dart`
- `lib/features/ai_assistant/domain/repositories/assistant_repository.dart`
- `lib/features/ai_assistant/domain/usecases/assistant_actions.dart`
- `lib/features/ai_assistant/presentation/cubit/assistant_cubits.dart`
- `lib/features/ai_assistant/presentation/screens/chat_screen.dart`
- `lib/features/ai_assistant/presentation/screens/voice_assistant_screen.dart`
- `lib/features/app_control/data/app_control_mock_data_source.dart`
- `lib/features/app_control/domain/app_commands.dart`
- `lib/features/app_control/presentation/cubit/app_control_cubit.dart`
- `lib/features/app_control/presentation/screens/app_control_screen.dart`
- `test/features/assistant/assistant_test.dart`
- `test/features/assistant/phase_2b_widget_test.dart`
- `docs/PHASE_2B_REPORT.md`
