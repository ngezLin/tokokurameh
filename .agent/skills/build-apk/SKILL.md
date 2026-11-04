---
name: build-apk
description: Compile the Tokoku Rameh Flutter mobile client release APK (handling multi-drive D: pub-cache and Freezed/Drift code generation) and upload to the VPS (/var/www/tokokurameh/app-release.apk).
---

# Build APK & Upload Skill - Tokoku Rameh

This skill defines the complete runbook for building the **Tokoku Rameh** Flutter Android client app (`mobile`) and publishing/uploading the APK to the production VPS.

---

## 1. Environment & Prerequisites

* **Flutter SDK**: 3.47.0+ (Dart 3.13+)
* **Java JDK**: Microsoft OpenJDK 17 (`C:\Program Files\Microsoft\jdk-17.0.20.8-hotspot`)
* **Project Root**: `d:\projects\tokokurameh\mobile`
* **Target VPS**: `root@202.10.40.209`
* **Target VPS Destination**: `/var/www/tokokurameh/app-release.apk`

---

## 2. Multi-Drive & Pub Cache Configuration

> [!IMPORTANT]
> Because the project resides on drive `D:\`, Gradle's Kotlin daemon crashes if the Pub cache defaults to `C:\Users\...\AppData\Local\Pub\Cache` (`IllegalArgumentException: this and base files have different roots`).
>
> **Always** set `$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"` before running `flutter pub get`, `dart run build_runner`, or `flutter build apk`.

---

## 3. Build & Upload Process

### Option 1: Automated Script (Recommended)
Run from the repository root:
```powershell
.\scripts\build-upload-apk.ps1
```

---

### Option 2: Step-by-Step Manual Commands

#### Step 1: Set Pub Cache & Navigate to Mobile Directory
```powershell
Set-Location "d:\projects\tokokurameh\mobile"
$env:PUB_CACHE = "D:\projects\tokokurameh\.pub-cache"
```

#### Step 2: Code Generation (Freezed & Drift)
Run whenever database models, providers, or freezed models are updated:
```powershell
dart run build_runner build --delete-conflicting-outputs
```

#### Step 3: Run Static Analysis (Must Report 0 Errors)
```powershell
flutter analyze --no-fatal-infos
```

#### Step 4: Compile Production Release APK
```powershell
$buildDate = Get-Date -Format "ddMMyyyy"
flutter build apk --release --dart-define=BUILD_DATE=$buildDate
```
* **Compiled APK Output**:
  `d:\projects\tokokurameh\mobile\build\app\outputs\flutter-apk\app-release.apk`

#### Step 5: Upload APK to Production VPS
```powershell
scp "d:\projects\tokokurameh\mobile\build\app\outputs\flutter-apk\app-release.apk" "root@202.10.40.209:/var/www/tokokurameh/app-release.apk"
```

#### Step 6: Verify Remote File
```powershell
ssh root@202.10.40.209 "ls -lh /var/www/tokokurameh/app-release.apk"
```

---

## 4. Troubleshooting

* **Kotlin Daemon base file roots error**: Ensure `$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"` is active in the current PowerShell terminal session.
* **Corrupted build state / Gradle cache**:
  ```powershell
  flutter clean
  $env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"
  flutter pub get
  dart run build_runner build --delete-conflicting-outputs
  flutter build apk --release
  ```
* **Install directly on connected physical phone / emulator via ADB**:
  ```powershell
  adb install -r "d:\projects\tokokurameh\mobile\build\app\outputs\flutter-apk\app-release.apk"
  ```
