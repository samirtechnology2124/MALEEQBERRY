# Google Play Data Safety Preparation — MALEEQBERRY

**Assessment status: NOT TESTED for final release.** This source review is evidence for the eventual Play Console declaration, not a completed declaration. Do not submit answers until the release dependency graph, merged manifest and device behavior have been checked.

## Data used by app features

| Data | Feature | Source-level storage/handling |
|---|---|---|
| Customer name and optional reference | Customer profiles | App-private SQLite |
| Measurements, unit and fitting history | Measurement records | App-private SQLite |
| Style notes and favourites | Local tailoring workflow | App-private SQLite |

The reviewed source has no account, remote API, HTTP client, analytics, advertising, crash reporting, cloud sync, export or sharing implementation. Supplied lookbook JPEGs are bundled Flutter assets. Customer information has no implemented off-device transmission path in the inspected Dart source.

## Evidence and limits

- Android main/debug/profile source manifests declare no `<uses-permission>` entries, including INTERNET.
- The main application disables backup and extraction rules exclude app data from cloud backup and device transfer.
- `pubspec.yaml`, `pubspec.lock`, `.dart_tool/package_config.json`, Dart imports and Android source manifests were reviewed. Declared dependencies are Flutter, `material_ui`, `path`, `sqflite`, with Flutter test/lint and `sqflite_common_ffi` test dependencies. The lock graph contains UI, SQLite, testing and utility packages; no advertising, analytics, Firebase, authentication or cloud-service package was identified.
- The app uses local SQLite via `sqflite`; the FFI package is declared as dev dependency for tests.
- `flutter pub get`, Flutter tests, merged release manifest inspection, native SDK inspection and on-device network/airplane-mode checks were not completed because Flutter could not write its SDK lockfile outside the workspace.

## Suggested Play Console answers

The source review supports preparing **No** for data collected/shared, because all declared customer record handling is local and no transmission mechanism or service SDK was found. Treat these answers as **NOT TESTED** until the final release checks above are complete. Do not claim the declaration has been submitted or accepted. Google Play approval is not claimed.
