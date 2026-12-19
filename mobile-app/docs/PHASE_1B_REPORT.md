# CURA Phase 1B implementation report

19 December 2026 · D:\cura_flutter · Awaiting approval

## Outcome

Implemented Permissions & privacy, Choose a mode, persistent interface preferences and integration with authentication, GoRouter, themes, accessibility and adaptive navigation. The five Phase 1A screens remain. The shared starter Home displays the active interface and provides shortcuts to change it and review privacy. No mode-specific dashboards or Phase 1C features were added.

The reference files were read from D:\CURA-Workspace. They included cura_flutter/docs/ARCHITECTURE_BLUEPRINT.md, cura_flutter/docs/MASTER_IMPLEMENTATION_PROMPT.md, src/app/CuraApp.tsx, src/app/cura/{System.tsx,ui.tsx,model.ts,catalog.ts,palette.ts} and src/styles/cura.css. Neither the previous project, Figma source nor NutriVision was edited.

## User journeys

| Entry | Result |
| --- | --- |
| Last onboarding slide | Choose a mode opens the preview at /onboarding/modes. Sign-in remains available. A confirmed choice waits in memory for sign-in. Guest users cannot reach Home. |
| New registration | /privacy opens with all five options off. Continue to modes works without opting into any permission. Registration starts a fresh profile even if the sample address was previously used. |
| First login or older session without a saved mode | /modes asks for an explicit choice unless a pre-login choice was confirmed. |
| Interrupted registration | Restores the privacy step or the mode picker according to progress. |
| Returning user | The saved mode opens the shared Home. A safe pending /home link retains its query. |
| Change preferences | Home and More open both screens. Privacy selections save immediately. Mode changes require confirmation. Cancel leaves the selection unchanged. |
| Logout | Clears the active in-memory selection and consent state. Profile preferences remain on the device for the next sign-in. |

The Flutter flow adds authentication before the protected shell, including when a mode was previewed on onboarding. The Figma prototype can jump directly to individual dashboards. The shared Home is the Phase 1B destination for all four modes.

## Architecture and data boundaries

- The onboarding feature owns AppMode, ConsentOption, ModePreferences, ModeCubit and the new screens. The previous router-local enum was replaced with a domain enum using the same IDs.
- GetIt manages a single ModeCubit. It observes AuthCubit, resets on logout and ignores stale write completions after a profile switch. GoRouter observes both Cubits. A registration marker distinguishes setup from ordinary sign-in. Shell access requires an authenticated session and completed selection.
- PrefsService writes one JSON record per profile in SharedPreferences. It contains the mode, privacy step and selected preview options. Invalid modes require selection again. Only recognized option IDs are read. The active flow uses profile records instead of the older device-wide default so a new profile never inherits another profile’s choices.
- Mock accounts share a UID, so the local preference key contains the normalized sample email. Live keys use the user ID in a separate namespace. These preferences are unencrypted and remain after logout. Use fictional demo addresses. The mock does not verify identity. Production storage, retention and server authorization require separate review.
- Microphone, notifications, location sharing, Bluetooth and data sharing are optional and revocable. No OS permission calls, tracking, device connections, sharing, patient data requests or role changes occur. Caregiver is an interface preference only. No backend endpoints were added.
- The UI uses existing CURA color tokens, Inter and IBM Plex Sans Arabic. New screens follow the Phase 1A bilingual helper. Navigation uses the existing localized resources. The layout supports RTL, system text scaling, reduced motion, high contrast and large targets. Alzheimer’s mode applies a 1.14 minimum text scale and 54 dp minimum for shared buttons and navigation. Larger accessibility settings take precedence.

## Figma mapping

| Mode | ID | Token | Dark | Light | Primary navigation IDs before More |
| --- | --- | --- | --- | --- | --- |
| Normal | normal | mint | #35D5C8 | #087F78 | home, voice, chat |
| Alzheimer’s | alz | cyan | #36BDE8 | #08799B | alz-home, family, sos |
| ADHD | adhd | violet | #AD76EF | #7544A5 | current, planner, timer |
| Caregiver | care | blue | #5A8DEE | #3566BD | care-home, tracking, med-manage |

Simple navigation keeps two primary entries plus More except in Alzheimer’s mode, where the fixed three plus More remain. Unimplemented destinations retain the planned-feature notice. The mode picker uses bordered rows, 39 dp icon tiles with tinted fills, a confirmation dialog and an explicit caregiver access notice. Privacy uses the Figma notice and five checkbox panels. Icons use Flutter Material equivalents.

## Verification

| Check | Result |
| --- | --- |
| Full project dart analyze | Exit 0, no issues |
| Full Flutter test suite with --no-pub | Exit 0, 41 passed, 0 failed, 0 skipped |
| Existing regression tests | All 33 retained and passed |
| Additional tests | 8 passed |
| Dependency lock | Unchanged |

Earlier journey tests were extended with the interactive privacy and mode steps before Home assertions. The Arabic registration test checks the localized logout tooltip. No tests were removed or skipped.

The eight new cases exercise registration and interrupted setup, consent revocation and account isolation, pre-login preview and cancellation, all four color pairs and navigation sets, Arabic dark RTL at 320 logical pixels and 1.7x text, malformed saved values, protected routes and logout during registration, and Arabic light mode changes through More. Restart tests rebuild the widget tree and GetIt container over mock preferences. They do not launch a device process.

Tests used the installed Flutter tools with a temporary project-local cache. An initial restart test stalled while disposing GetIt under Flutter’s simulated clock. Moving disposal into WidgetTester.runAsync resolved it. No APK, emulator, device, screen-reader audit, pixel comparison or real backend verification was performed. Kotlin, AGP, Gradle and dependency versions were unchanged.

## Files added or modified

- `lib/app.dart`
- `lib/core/di/injection_container.dart`
- `lib/core/router/app_router.dart`
- `lib/core/router/bottom_navigation_handler.dart`
- `lib/core/router/route_names.dart`
- `lib/core/services/prefs_service.dart`
- `lib/core/widgets/app_button.dart`
- `lib/core/widgets/app_shell.dart`
- `lib/core/widgets/cura_bottom_nav_bar.dart`
- `lib/features/auth/presentation/cubit/auth_cubit.dart`
- `lib/features/auth/presentation/cubit/auth_state.dart`
- `lib/features/auth/presentation/widgets/auth_form.dart`
- `lib/features/home/presentation/screens/home_screen.dart`
- `lib/features/onboarding/domain/entities/app_mode.dart`
- `lib/features/onboarding/presentation/cubit/mode_cubit.dart`
- `lib/features/onboarding/presentation/screens/mode_selection_screen.dart`
- `lib/features/onboarding/presentation/screens/onboarding_screen.dart`
- `lib/features/onboarding/presentation/screens/privacy_permissions_screen.dart`
- `lib/features/onboarding/presentation/widgets/mode_style.dart`
- `lib/features/onboarding/presentation/widgets/setup_page.dart`
- `test/phase0_widget_test.dart`
- `test/widget_test.dart`
- `test/features/onboarding/phase_1b_test.dart`
- `test/support/setup_steps.dart`
- `docs/PHASE_1B_REPORT.md`

Work stops at Phase 1B pending approval.
