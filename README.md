# SkillBridge Flutter

Flutter demo implementation of the SkillBridge AI prototype. All data and auth remain local to the demo; no production service or credential is used. The Figma file is unchanged.

## Run

```sh
flutter pub get
flutter run
```

For web:

```sh
flutter run -d chrome
```

The onboarding screen includes **Demo Nadia · tanpa daftar** for a quick local entry. Account registration, sign-in, email verification, and password recovery use demo credentials and a local code only.

## Quality checks

```sh
flutter analyze
flutter test
```

Browser integration test (requires ChromeDriver on port 4444):

```sh
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart -d chrome
```

The current form state is local to the screen. It does not call a backend. The supplied font files are Fanwood Text and Alegreya Sans from Google Fonts; their OFL license files are in `assets/fonts/`.

## Main files

- `lib/skillbridge_flow_screens.dart` — onboarding, analysis, roadmap, activity, notifications, and app navigation.
- `lib/features/agent/presentation/demo_service_screens.dart` — local CareerBridge conversation, retry and human decision controls.
- `lib/features/authentication/data/local_auth_repository.dart` — local auth, registration, and email-code validation.
- `lib/profile_setup_screen.dart` — profile form, responsive scrolling, validation, and local form state.
- `assets/figma/` — original Figma SVG icons and the full design export used for implementation.
- `test/profile_setup_screen_test.dart` — core UI, interaction, and viewport tests.
- `screenshots/profile_setup_390x844.png` — reference-size review capture.
