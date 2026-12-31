# Local setup

1. Install Flutter and Dart compatible with the SDK constraints in the selected `pubspec.yaml`. Run `flutter doctor` before building.
2. Start with a separate development Firebase project. Configure Authentication, Realtime Database, Cloud Firestore and Storage as needed. Review the rules in [platform](../platform) before connecting clients.
3. From each app directory run `flutter pub get`. Use the FlutterFire CLI to generate options for your project. Add your own Android and iOS configuration files locally. Review the web options in `admin_web/lib/main.dart`.
4. Search for `demo-ride-local`, `REPLACE_WITH_YOUR_API_KEY`, `G-XXXXXXXXXX` and `example.invalid` when configuring a local environment. Set platform map keys and replace any remaining placeholders using local settings. Some older clients have their own map settings.
5. If the Android Gradle wrapper is absent, regenerate it locally with the Gradle version in `gradle-wrapper.properties`. Keep signing keys outside version control.

## Development commands

From a configured main mobile app directory, run the following commands with a test device attached.

```sh
flutter analyze
flutter test
flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_LOCAL_KEY
```

For the operator dashboard, use `flutter run -d chrome` inside `platform/admin_web`. In `platform/functions`, run `npm ci --ignore-scripts` followed by `npm run build`. Test server behavior locally with Firebase emulators and synthetic accounts.

## Manual smoke test

Check login for each role, create a test trip, accept it from a test driver, follow state changes on the dashboard, and verify cancellation and reconnection. Confirm authorization boundaries before enabling any real user data.
