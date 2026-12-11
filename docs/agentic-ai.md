# Agentic AI Setup — Tokoku Rameh

> How this repository's AI coding agents are configured, what they know, and how to work with (or extend) them.
>
> **Audience:** developers and maintainers using an AI coding assistant (Kilo, Claude Code, Antigravity/Gemini, Cursor, etc.) on this repo.
> **Last verified:** 2026-12-11 against the current `main` working tree.

---

## 1. What "agentic AI" means here

This repo has **no runtime AI feature** in the product (no LLM calls in the API, web, or mobile code). "Agentic AI" refers to the **AI coding agents that assist development** — the configuration that gives an assistant the project's rules, skills, and runbooks so it can act autonomously and consistently.

It has four layers:

| Layer | Where | Purpose |
|-------|-------|---------|
| **Harnesses** | Kilo / Claude Code, Antigravity (Gemini) | The agent runtime that reads config and executes tools |
| **Skills** | `.agent/skills/` (repo), `~/.claude/skills/` (global) | Named, invocable runbooks (`SKILL.md`) |
| **Subagents** | `~/.claude/agents/` (global) | Specialized delegated workers (SEO suite) |
| **Knowledge base** | `docs/llm-context/` | Durable rules, guidelines, lessons, and per-area skills |

```mermaid
graph TD
    Dev[Developer prompt] --> Harness{Agent harness}
    Harness -->|reads| Rules[docs/llm-context/CLAUDE.md<br/>GUIDELINES / SKILLS / LESSONS]
    Harness -->|auto-discovers| RepoSkills[.agent/skills/*/SKILL.md<br/>build-apk · deploy-api]
    Harness -->|auto-discovers| GlobalSkills[~/.claude/skills/*<br/>pen-testing · seo]
    Harness -->|delegates to| Subagents[~/.claude/agents/seo-*.md]
    Harness -->|runs| Tools[Shell · Read/Edit/Write · Git · SSH · browser]
    Tools --> Repo[(Repo: app/api · app/web · app/mobile · deploy · docs)]
```

---

## 2. Harnesses

### 2.1 Kilo / Claude Code (`.claude`)
- Reads repo rules from `docs/llm-context/CLAUDE.md` (and `GUIDELINES.md`, `SKILLS.md`, `LESSONS.md`).
- Auto-discovers skills from `~/.claude/skills/<name>/SKILL.md` and subagents from `~/.claude/agents/*.md`.
- Has read/write/edit, shell, git, and browser tools; permissions are policy-gated (see §8).

### 2.2 Antigravity / Gemini (`.antigravitycli`)
- `.antigravitycli/1aaffcf5-aef3-4a01-ba06-71df8b0fd089.json` is a pointer to the active Gemini project config at `C:/Users/vince/.gemini/config/projects/<id>.json`.
- Antigravity uses the same `docs/llm-context/CLAUDE.md` workflow rules (plan-first, lessons loop, verification).

---

## 3. Skills (invocable runbooks)

A skill is a folder with a `SKILL.md` whose YAML frontmatter has `name` and `description`; the body is the runbook. The harness matches the `description` to the task and loads the body on demand.

### 3.1 Repo-scoped skills — `.agent/skills/`
These ship with the repo and are available to any agent working here.

| Skill | Description (from frontmatter) | Key details |
|-------|-------------------------------|-------------|
| **`build-apk`** | Compile the Tokoku Rameh Flutter mobile client release APK (multi-drive `D:` pub-cache, Freezed/Drift codegen) and upload to the VPS (`/var/www/tokokurameh/app-release.apk`). | Sets `PUB_CACHE=D:\projects\tokokurameh\.pub-cache`; `dart run build_runner build`; `flutter analyze --no-fatal-infos`; `flutter build apk --release --dart-define=BUILD_DATE=…`; `scp` to `root@202.10.40.209`. |
| **`deploy-api`** | Deploy the Go API to production: build a Linux binary locally, back up native MySQL, transfer over SSH, restart the systemd service. | Runs `deploy/scripts/deploy-backend.ps1`; **no Docker** in prod; loopback bind `127.0.0.1:8080`; rollback via `bin/tokokurameh-api.previous`. |

### 3.2 Global skills — `~/.claude/skills/`
Installed on the machine, usable across all projects.

| Skill | Description (from frontmatter) | Notes |
|-------|-------------------------------|-------|
| **`pen-testing`** | Plan and triage **authorized** pen tests of QA-lab targets — recon, OWASP Top 10 web/API testing, scan triage (Nmap/Nikto/ZAP), findings write-up. Active testing requires confirmed scope + explicit approval. | Guarded: in-scope only, passive before active, no destructive/DoS/evasion. Produced `docs/security/pentest-2026-12-11.md`. |
| **`seo`** | Full SEO toolkit (technical, content, local/maps, schema, backlinks, performance, CWV, GA4/GSC/DataForSEO). | Bundles `scripts/`, `references/`, `data/`, and an `extensions/banana` image-gen add-on. |

### 3.3 How a skill is discovered
- The harness lists skills by their `description`; when your request matches, it injects the `SKILL.md` body.
- **Relative paths inside a skill are relative to that skill's folder** (e.g. `scripts/`, `references/`).
- To force a skill, name it explicitly ("use the `deploy-api` skill to ship").

---

## 4. Subagents — `~/.claude/agents/`

Subagents are specialized workers a parent agent can delegate to (each runs in its own context). This machine ships an **SEO suite**:

`seo-agentic`, `seo-backlinks`, `seo-cluster`, `seo-content`, `seo-dataforseo`, `seo-drift`, `seo-ecommerce`, `seo-flow`, `seo-geo`, `seo-google`, `seo-image-gen`, `seo-local`, `seo-maps`, `seo-matomo`, `seo-performance`, `seo-schema`, `seo-sitemap`, `seo-sxo`, `seo-technical`, `seo-visual`.

Use a subagent when a task is large and self-contained (e.g. "audit local SEO for store X") so the parent's context stays clean.

---

## 5. LLM knowledge base — `docs/llm-context/`

This is the durable "memory" the agent reads. It is the single source of truth for how to work on this project.

| File | Role |
|------|------|
| **`CLAUDE.md`** | Root operating rules: plan-first, self-improvement loop, verify-before-done, autonomous debugging, task management, core principles, project context. **Read this first.** |
| **`GUIDELINES.md`** | Code style & patterns per stack (React/Tailwind theme, Go/Gin/GORM layering, imports, error handling, security). |
| **`SKILLS.md`** | Index of engineering runbooks (`deploy_skills.md`, `api_reference.md`, `backend.md`, `build_mobile.md`, `mobile.md`). |
| **`LESSONS.md`** | Accumulated pitfalls to avoid (e.g. Go multi-type `case` type-assertion panic; `json:"-"` on password fields; N+1 joins; Riverpod dialog rebuild traps). |
| **`skills/*.md`** | Deep per-area references (see §5.1). |

### 5.1 `docs/llm-context/skills/`
| File | Contents |
|------|----------|
| `api_reference.md` | Endpoint catalog, RBAC (`dev` > `owner` > `admin` > `cashier`), multi-store resolution, query params, security policies. |
| `backend.md` | Go/Gin/GORM conventions: Model-Service-Controller, row locks, SQLi prevention, safe type assertions, pagination, transactions. |
| `deploy_skills.md` | Cross-compile, SCP, systemd deploy runbook. |
| `build_mobile.md` | Flutter release APK build, Gradle/JCenter workarounds, verification. |
| `mobile.md` | Flutter/Riverpod UI patterns, Dio interceptors, dialog rebuilds, Indonesian localization. |

> **Note:** `CLAUDE.md` links to these using absolute `file:///C:/Projects/klampisdepo/...` paths from the original machine. On this checkout they live under `docs/llm-context/`; treat those links as relative to this folder.

---

## 6. Workflow conventions the agent follows

From `docs/llm-context/CLAUDE.md`:

1. **Plan first** — for any non-trivial task (3+ steps or architectural change), enter plan mode and write/update `implementation_plan.md`.
2. **Get approval** — confirm the plan before implementing.
3. **Track progress** — mark items complete in `task.md`.
4. **Verify before done** — never mark complete without proof (build, vet/lint, tests, manual check).
5. **Document results** — update `walkthrough.md` when finished.
6. **Self-improvement loop** — after a major task or user correction, append the pattern to `LESSONS.md`.

**Core principles:** simplicity first · human & local tone (no startup jargon) · no lazy/temporary fixes · minimal-impact changes.

> `implementation_plan.md`, `task.md`, and `walkthrough.md` are **session artifacts** created on demand; they are not committed unless a task requires it. (Plans created by the Kilo harness land under `.kilo/plans/`.)

---

## 7. Automation & commands

### 7.1 Local development (`package.json`)
```powershell
npm run install:all   # npm install (root+web) + go mod tidy (api)
npm start             # concurrently: API (go run main.go) + web (npm run dev)
npm run start:api     # API only
npm run start:web     # web only
```

### 7.2 Production API deploy
```powershell
.\deploy\scripts\deploy-backend.ps1              # build + backup + deploy + health check
.\deploy\scripts\deploy-backend.ps1 -SkipBackup  # only if a verified backup already exists
```
Target: `root@202.10.40.209`, `/var/www/tokokurameh`, systemd `tokokurameh-api` on `127.0.0.1:8080`.

### 7.3 Mobile release APK
```powershell
$env:PUB_CACHE = "D:\projects\tokokurameh\.pub-cache"
cd mobile; dart run build_runner build --delete-conflicting-outputs
flutter analyze --no-fatal-infos
flutter build apk --release --dart-define=BUILD_DATE=(Get-Date -Format ddMMyyyy)
```

### 7.4 CI (`.github/workflows/`)
- **`backend-ci.yml`** — `go mod` verify, formatting, `go vet`, race tests, Linux AMD64 build.
- **`mobile-ci.yml`** — generated-code check, `flutter analyze`, tests, debug APK artifact.

---

## 8. Security & guardrails for agents

Agents run with real shell/git/SSH tools, so these boundaries apply (enforced by policy + the `pen-testing` skill guardrails):

- **Secrets:** never commit or print `.env`, `JWT_SECRET`, DB credentials, tokens, or customer PII. `.env` reads may require explicit approval.
- **Destructive actions:** never run `reboot` / `systemctl restart mysql` / `service restart` against production; never mass-delete/modify live customer data.
- **Production DB:** take a verified backup before any schema/data change; prefer a local or isolated test tenant for active testing.
- **Git:** only commit/push/PR when explicitly requested; stage only intended files.
- **Scope:** active security testing requires confirmed scope and explicit approval (per `pen-testing`).

---

## 9. Extending the agent setup

### Add a repo skill
1. Create `.agent/skills/<name>/SKILL.md`.
2. Frontmatter:
   ```yaml
   ---
   name: <name>
   description: <one sentence describing WHEN to use it — the harness matches on this>
   ---
   ```
3. Body: numbered runbook with exact commands; put scripts/references in the same folder and reference them relatively.
4. Keep the `description` action-oriented ("Use when the user asks to …").

### Add a subagent (Claude Code)
- Add `~/.claude/agents/<name>.md` with frontmatter (`name`, `description`, tools) and a focused system prompt. Delegate large, self-contained work to it.

### Add a lesson
- After a correction, append a dated entry to `docs/llm-context/LESSONS.md` with **Lesson** + **Pattern** so future sessions avoid the trap.

---

## 10. Quick inventory

```
Repo skills:      .agent/skills/build-apk · deploy-api
Global skills:    ~/.claude/skills/pen-testing · seo
Global subagents: ~/.claude/agents/seo-* (20)
Rules:            docs/llm-context/CLAUDE.md
Guidelines:       docs/llm-context/GUIDELINES.md
Skill index:      docs/llm-context/SKILLS.md
Lessons:          docs/llm-context/LESSONS.md
Deep refs:        docs/llm-context/skills/{api_reference,backend,deploy_skills,build_mobile,mobile}.md
Harness pointers: .antigravitycli/<id>.json → ~/.gemini/config/projects/<id>.json
Deploy scripts:   deploy/scripts/{deploy-backend,build-upload-apk}.ps1
CI:               .github/workflows/{backend-ci,mobile-ci}.yml
```

---

## 11. Troubleshooting

| Symptom | Fix |
|---------|-----|
| Agent ignores project rules | Ensure it opened the repo root so `docs/llm-context/CLAUDE.md` is loaded; state the rule explicitly. |
| Skill not triggering | Its `description` didn't match your request — name the skill explicitly, or tighten the description. |
| Skill paths broken | Skill-relative paths resolve from the skill folder; verify `scripts/`/`references/` exist there. |
| `build-apk` Kotlin daemon crash | Set `$env:PUB_CACHE="D:\projects\tokokurameh\.pub-cache"` (multi-drive root issue). |
| `deploy-api` fails health check | `ssh root@202.10.40.209 "journalctl -u tokokurameh-api -n 100 --no-pager"`; rollback `bin/tokokurameh-api.previous`. |
