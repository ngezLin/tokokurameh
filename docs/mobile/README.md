# Mobile POS

The Flutter application is in `app/mobile` and requires the Dart SDK constraint declared in its `pubspec.yaml`.

From that directory:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

When generated model code needs updating, run:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

The repository-root script `.\deploy\scripts\build-upload-apk.ps1` builds the release APK and uploads it. Use `-SkipUpload` for a local build or `-RunCodeGen` when generation is needed.
