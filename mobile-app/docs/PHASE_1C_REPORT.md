# CURA Phase 1C implementation report

19 December 2026 · D:\cura_flutter

## Outcome

Implemented Accessibility and Profile & settings. Both are available from More. Profile & settings also links to the accessibility editor, mode picker and privacy screen. The existing 41 tests were left unchanged. Eight new widget tests bring the passing total to 49.

The read-only Figma Make references included D:\CURA-Workspace\src\app\cura\System.tsx, catalog.ts, model.ts and ui.tsx, plus src/styles/cura.css. The implementation uses Flutter Material controls, the existing CURA palette and fonts, the Figma panel and control spacing, bilingual copy, and directional layouts. It reuses the existing adaptive shell, setup page, text fields, buttons and orb. The mode tile and settings links now share CuraLinkRow.

## Accessibility

- Text size runs from 100% to 125% in 5% steps. Speech speed runs from 0.6× to 1.4× in 0.1× steps. Both sliders have accessible labels and formatted values.
- High contrast, reduced motion, page-title reading, simplified navigation and large buttons use labeled checkboxes. A draft updates the example text, contrast border, orb motion and sample button. Reset draft only resets the editor. Apply settings persists through AccessibilityCubit and PrefsService and reports the outcome.
- The app uses the larger of the system text scale and the configured minimum. System high contrast and reduced motion remain effective. The existing Alzheimer’s minimums, simplified navigation rules and large-target sizing remain in effect.
- Speech preferences persist. No speech engine is installed. The screen explains the limitation and Hear a sample displays an unavailable message. Screen-reader semantics remain available independently of the speech preference.

## Profile, session and privacy

- Authenticated users see their current name and email. The mock session accepts trimmed, nonblank display names. AuthCubit calls UpdateDisplayName through the repository and data source. AuthSessionService checks session ownership before and after the operation, and the mock verifies both the demo ID and the account email.
- A saved name survives restoration of the same local session. Signing out removes the demo session and display name. This is session editing, with no permanent account directory or server profile update. The live data source has no profile endpoint and editing is disabled in live mode.
- Appearance supports Dark, Light and System. English and Arabic changes update directionality and typography. ThemeCubit, LocaleCubit and AccessibilityCubit store device preferences. The selectors stack at smaller widths and larger text scales.
- The demo notification checkbox uses the same account-specific ModeCubit consent as Permissions & privacy. It requests no OS permission and sends no notification. Logout retains mode and consent for that profile. Caregiver mode continues to confer no patient access.
- Settings asks for confirmation before ending the session. Cancel preserves it. Confirmation checks that the same session is still current and returns the user to sign-in. Existing logout shortcuts on earlier screens retain their previous behavior.
- The splash link opens a dismissible authenticated preview. Notifications and device management explain unavailable delivery, pairing and biometric sign-in. No integrations or mock authorization grants were added.
- GoRouter protects /settings and /accessibility, and the internal redirect allowlist can resume those destinations after sign-in and required setup.

## Verification evidence

| Check | Result |
| --- | --- |
| Project-wide dart analyze | Exit 0, no issues found |
| Targeted Phase 1C widget suite | 8 passed |
| Complete Flutter test suite with --no-pub | Exit 0, 49 passed, 0 failed, 0 skipped |
| Previous tests | 41 retained without edits |
| Dependency lock | SHA-256 1FB26FE7E9FF42D6C99F274C6CC31BE6E499AFF99119D868970E48CE16E89D1C, unchanged |

The full test log ended with `00:13 +49: All tests passed!`. Flutter ran using the installed tool snapshot and a temporary project-local SDK cache because the installed SDK cache lock is inaccessible. No dependencies were installed or upgraded.

### New regression coverage

1. Draft, preview, reset and apply for all seven accessibility preferences, including restoration, simplified navigation and 56 dp targets.
2. System, light and dark appearance, English and Arabic switching and restoration.
3. Display name validation, whitespace trimming, saved session restoration and stable session identity.
4. Shared notification consent, revocation through Privacy, mode switching and independent preference retention.
5. More to Profile & settings, canceled logout, confirmed logout and denied editing after logout.
6. Arabic RTL at 320 × 640 logical pixels with 1.7× system text, high contrast and reduced motion, including feedback for unavailable speech.
7. Signed-out profile deep link protection and return to the intended profile after authentication.
8. More to Accessibility, unavailable device feedback and returning from the splash preview without changing the session.

The initial deep-link test used the same address as the login placeholder. A distinct test identity and assertions for the profile controls now distinguish an example hint from actual user information.

## Limitations and scope

Restoration tests rebuild the Flutter tree and GetIt services using mocked preferences. They do not establish device-process restart behavior. No emulator, physical device, screen-reader audit, pixel comparison, live backend or real biometric, TTS or notification test was performed. The existing demo storage uses local SharedPreferences. Use fictional demo details. No APK was generated. No changes were made to Gradle, AGP, Kotlin, dependency versions, NutriVision, Figma sources or the previous workspace. Phase 2 remains unstarted.

## Files added or modified

- `lib/app.dart`
- `lib/core/accessibility/accessibility_cubit.dart`
- `lib/core/di/injection_container.dart`
- `lib/core/router/app_router.dart`
- `lib/core/router/bottom_navigation_handler.dart`
- `lib/core/router/route_names.dart`
- `lib/core/services/prefs_service.dart`
- `lib/core/theme/theme_cubit.dart`
- `lib/core/widgets/app_button.dart`
- `lib/core/widgets/cura_link_row.dart`
- `lib/features/auth/data/datasources/auth_mock_datasource.dart`
- `lib/features/auth/data/datasources/auth_remote_datasource.dart`
- `lib/features/auth/data/repositories/auth_repository_impl.dart`
- `lib/features/auth/domain/repositories/auth_repository.dart`
- `lib/features/auth/domain/usecases/update_display_name.dart`
- `lib/features/auth/presentation/cubit/auth_cubit.dart`
- `lib/features/onboarding/presentation/widgets/mode_style.dart`
- `lib/features/settings/presentation/screens/accessibility_screen.dart`
- `lib/features/settings/presentation/screens/settings_screen.dart`
- `lib/features/settings/presentation/widgets/profile_preferences.dart`
- `lib/features/settings/presentation/widgets/settings_panel.dart`
- `lib/features/splash/presentation/screens/splash_screen.dart`
- `test/features/settings/phase_1c_test.dart`
- `docs/PHASE_1C_REPORT.md`
