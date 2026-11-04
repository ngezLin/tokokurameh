# Mobile Build Skills & Runbook (Flutter / Android) - Tokoku Rameh

This guide documents the exact environment prerequisites, code generation procedures, multi-drive troubleshooting, build commands, and pre-push verification checklist for the **Tokoku Rameh** Flutter mobile app (`mobile`).

---

## 1. Environment & Toolchain Prerequisites

* **Flutter SDK**: 3.47.0+ (Dart 3.13+)
* **Java Development Kit**: Microsoft OpenJDK 17 (`C:\Program Files\Microsoft\jdk-17.0.20.8-hotspot`)
* **Target Platforms**: Android (Mobile only; Windows desktop is disabled)
* **Android SDK Platforms**: 33, 34, 35, 36 & CMake 3.22.1

### Essential Setup Commands
```powershell
# Set Java JDK 17 for Flutter
flutter config --jdk-dir "C:\Program Files\Microsoft\jdk-17.0.20.8-hotspot"

# Disable Windows desktop target (Mobile-only project)
flutter config --no-enable-windows-desktop

# Accept Android SDK licenses
flutter doctor --android-licenses

# Verify environment
flutter doctor -v
```

---

## 2. Windows Multi-Drive & Pub Cache Strategy

> [!IMPORTANT]
> When the project repository resides on drive `D:\` and the default pub cache is on `C:\Users\<user>\AppData\Local\Pub\Cache`, Gradle's Kotlin daemon fails with `IllegalArgumentException: this and base files have different roots: C:\... and D:\...`.

### The Solution:
1. **Unify Pub Cache on Drive `D:`**:
   Always execute `flutter pub get` and build commands with `$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"`.
2. **Gradle In-Process & Non-Incremental Flags**:
   Ensure `mobile/android/gradle.properties` contains:
   ```properties
   kotlin.incremental=false
   kotlin.incremental.useClasspathSnapshot=false
   kotlin.compiler.execution.strategy=in-process
   ```

---

## 3. Code Generation (Freezed & Drift)

Whenever models, database tables, or providers change, run the build runner to regenerate `*.freezed.dart` and `*.g.dart` files:

```powershell
cd d:\projects\tokokurameh\mobile
$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"
dart run build_runner build --delete-conflicting-outputs
```

### Freezed 3.0 Compatibility Rules:
* All `@freezed` models must use `abstract class <Name> with _$<Name>`:
  ```dart
  @freezed
  abstract class ItemModel with _$ItemModel {
    const factory ItemModel({
      required int id,
      required String name,
      required double price,
      required int stock,
    }) = _ItemModel;

    factory ItemModel.fromJson(Map<String, dynamic> json) => _$ItemModelFromJson(json);
  }
  ```
* Router configuration uses standard `final routerProvider = Provider<GoRouter>((ref) { ... });` to avoid analyzer version locks.

---

## 4. Build Commands

### Option A: Automated One-Click Script
```powershell
.\scripts\build-upload-apk.ps1
```
*(Supports `-RunCodeGen` if models changed, or `-SkipUpload` for local-only build).*

### Option B: Step-by-Step Manual Build

#### Step 1: Code Quality Scan (Must Pass with 0 Errors)
```powershell
cd d:\projects\tokokurameh\mobile
flutter analyze
```

#### Step 2: Build Production Release APK
```powershell
cd d:\projects\tokokurameh\mobile
$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"
$buildDate = Get-Date -Format "ddMMyyyy"
flutter build apk --release --dart-define=BUILD_DATE=$buildDate
```
* **Output Location**: `mobile/build/app/outputs/flutter-apk/app-release.apk`

#### Step 3: Upload APK to Production VPS
```powershell
scp "mobile/build/app/outputs/flutter-apk/app-release.apk" "root@202.10.40.209:/var/www/tokokurameh/app-release.apk"
ssh root@202.10.40.209 "ls -lh /var/www/tokokurameh/app-release.apk"
```

#### Step 4: Build Debug APK (For Local Testing)
```powershell
cd d:\projects\tokokurameh\mobile
$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"
flutter build apk --debug
```
* **Output Location**: `mobile/build/app/outputs/flutter-apk/app-debug.apk`

#### Step 5: Full Clean Rebuild (If Build State Corrupts)
```powershell
cd d:\projects\tokokurameh\mobile
flutter clean
$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter build apk --release
```

---

## 5. Deployment & Testing on Device

### Run Live on Connected Android Phone / Emulator:
```powershell
cd d:\projects\tokokurameh\mobile
flutter run
```

### Install APK Directly via ADB:
```powershell
adb install -r d:\projects\tokokurameh\mobile\build\app\outputs\flutter-apk\app-release.apk
```

---

## 6. Pre-Push Verification Checklist

Before pushing any commits or requesting a deploy:
- [ ] `flutter analyze` reports 0 errors.
- [ ] `dart run build_runner build` runs cleanly with 0 conflicts.
- [ ] `flutter build apk --release` builds successfully.
- [ ] No hardcoded development secrets or debug tokens committed.
