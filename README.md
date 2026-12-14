# MALEEQBERRY

Offline Measurement & Lookbook App for Android, built with Flutter.

The V1 source includes local customer measurement profiles, edit history, a transparent fabric-planning estimator, a searchable style reference catalogue, local style notes, privacy controls, and a SQLite repository. No account, backend, remote image, ad or analytics integration is implemented.

## Development

Requirements: Flutter/Dart SDK compatible with the `pubspec.yaml` constraint, Android SDK platform 36, and Java 17. The application ID is `com.maleeqberry.offlinemeasurement`.

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

The app currently uses explicit labelled lookbook placeholders because no licensed fashion artwork was supplied. See `docs/asset-usage.md`. See `docs/final-implementation-report.md` for verification status and remaining release preparation.

Release signing must be configured by the publisher with their own key. Do not use the debug signing configuration for Play publication.
