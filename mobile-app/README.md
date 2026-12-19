# Cura — Flutter Clean Architecture

Feature-first Clean Architecture starter for Cura: Normal, Alzheimer's-support, ADHD-support and caregiver experiences.

**Important:** this is a starter scaffold, not a production-ready medical product. Authentication currently uses an explicitly labelled demo data source. Replace it with a real backend before release. AI, maps, push notifications and medical workflows are not yet integrated.

## Architecture
- Presentation: screens, widgets, Cubit/Bloc, states and events.
- Domain: entities, repository contracts and use cases.
- Data: remote/local data sources, models and repository implementations.
- Core: shared Dio client, error types, routing, dependency injection, theme and storage.

Dependency direction: `Screen → Cubit/Bloc → Use Case → Repository contract ← Repository implementation → Data source → API`.

## Setup
Install Flutter, then run:
```bash
flutter create --platforms=android,ios .
flutter pub get
flutter analyze
flutter test
flutter run
```
If you already have Android/iOS platform folders, do not regenerate them; run `flutter pub get`.

Set your real HTTPS backend URL in `lib/core/config/app_config.dart` or via `--dart-define=API_BASE_URL=https://...`. Implement endpoints in each remote data source. Never hardcode API/AI provider secrets in the Flutter app.

## GitHub
Create an empty GitHub repository, then:
```bash
git init
git add .
git commit -m "Initial Cura Flutter Clean Architecture"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/cura.git
git push -u origin main
```

## Roadmap
- [ ] Replace demo auth with backend endpoints, refresh tokens and server authorization.
- [ ] Implement reminders and offline behavior.
- [ ] Integrate a maps provider with runtime permissions and opt-in location sharing.
- [ ] Route AI through a secure backend proxy; confirm sensitive actions.
- [ ] Implement consent-based caregiver access, privacy controls and data deletion.
- [ ] Add unit, widget, Cubit/Bloc and integration tests.
- [ ] Test Arabic RTL, English LTR, accessibility and poor connectivity.
