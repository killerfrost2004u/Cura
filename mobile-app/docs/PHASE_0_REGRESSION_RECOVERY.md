# CURA Phase 0 regression recovery

Compared D:\cura_flutter against the read-only D:\CURA-Workspace\cura_flutter. Only the active project was edited. No Git history was available in the active directory. Both pubspec.lock files matched. The existing session tracker matched byte for byte, but the active app lacked much of the surrounding integration.

## Test inventory

| File under test/ | Carried forward | New | Total |
| --- | ---: | ---: | ---: |
| core/auth_session_service_test.dart | 2 | 0 | 2 |
| core/di_test.dart | 2 | 0 | 2 |
| core/error_handler_test.dart | 5 | 0 | 5 |
| core/theme_locale_accessibility_test.dart | 3 | 0 | 3 |
| features/auth/auth_cubit_test.dart | 3 | 2 | 5 |
| features/auth/remote_session_test.dart | 1 | 2 | 3 |
| phase0_widget_test.dart | 6 | 1 | 7 |
| features/auth/auth_state_test.dart | 2 | 0 | 2 |
| widget_test.dart | 4 | 0 | 4 |
| Total | 28 | 5 | 33 |

The earlier tree contained 24 tests, including two AuthState tests already in the active project. Preserved all six active tests. Restored 16 tests in the requested files plus six earlier widget and route checks in a separate file. AuthCubit tests supply the recovery use case. Widget tests now tap the interactive splash, use current button labels and disable the looping orb during settling. The original Phase 1A widget test file retained its SHA-256 hash.

Added tests for legacy split preferences and logout, malformed session precedence, protected deep-link resumption, missing live user ID with authentication headers skipped, and expired secure tokens.

## Integration changes

- Restored preference initialization, shared GetIt Cubits and disposal, explicit mock and live data sources, Dio client configuration, typed errors, token storage, auth header handling and sanitized logging. The default remains mock. The live branch uses only existing API constants.
- Restored repository session snapshots and transition protection. Both demo session formats are readable. The Phase 1A JSON record takes precedence. Logout clears both formats. Demo credentials never become live tokens.
- Restored protected shell gating, safe Home redirect handling, navigation placeholders and shared router refresh. Kept all five Phase 1A screens and the recovery flow. The public splash stays interactive.
- Restored preference-backed theme, locale, accessibility, localized shell resources and adaptive navigation. System language remains the default until a user preference is saved. App text scaling preserves larger system settings. The existing Phase 1A palette remains authoritative.

## Verification

Full-project dart analyze exited 0 with no issues. The complete Flutter test suite ran with --no-pub and exited 0 with 33 passes, no failures and no skips. Used installed Flutter tooling with a temporary project-local SDK cache because the system cache lock is inaccessible. No dependency upgrades or APK build. No emulator, physical device, production API or real secure-storage verification. Remote tests used intercepted Dio responses and mock storage. Password recovery remains demo-only. No Phase 1B screens were implemented.
