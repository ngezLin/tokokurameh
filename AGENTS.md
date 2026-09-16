# Klampisdepo Agent Guidelines & Rules

## 1. Git Branching Requirements
- **NEVER commit directly to `main`.**
- Always create a new branch with appropriate semantic prefix before implementing changes or replacing old code:
  - `feat/...` for new features
  - `fix/...` for bug fixes
  - `refactor/...` when replacing old code with new code or restructuring
  - `chore/...` for build/maintenance
  - `docs/...` for documentation
- Commit with clear conventional commit messages (e.g. `feat: ...`, `fix: ...`, `refactor: ...`).

## 2. CI/CD Verification
- Always ensure GitHub Actions CI/CD workflows (`ci.yml`, `cd.yml`) pass:
  - Check at https://github.com/ngezLin/klampisdepo/actions
- Before pushing, make sure local checks pass:
  - Go backend: `go vet ./...` & `go test ./...`
  - Flutter mobile: `flutter analyze` & `flutter test`

## 3. VPS Deployment (Docker)
- When deploying backend changes to VPS:
  - Must build the Docker image and deploy/run it on the VPS via SSH (`tokokurameh-backend` container).
  - Use `.\scripts\deploy-backend.ps1 -SkipBackup` or SSH + `docker compose up -d --build --no-deps backend`.
  - Verify container health and `curl https://api.klampisdepo.com/ping`.

## 4. Flutter Release APK Workflow
- Build: `flutter build apk --release --dart-define=BUILD_DATE=<DDMMYYYY>`
- Verify CI/CD passed.
- Copy to Downloads: `C:\Users\vince\Downloads\klampisdepo-release.apk`
- Upload to VPS: `scp mobile\build\app\outputs\flutter-apk\app-release.apk kd-vps:/var/www/klampisdepo/app-release.apk`
