# API Deployment Guide

> [!IMPORTANT]
> **Active Single Source of Truth**:
> This guide has been consolidated and updated with live production details in [`llm-context/skills/deploy_skills.md`](../../llm-context/skills/deploy_skills.md).
> Please refer to `llm-context/skills/deploy_skills.md` for the current VPS configuration, database backup runbook, and API binary deployment flow.

### Quick Deployment Summary
* **Production VPS Host**: `api.klampisdepo.com`
* **SSH User / Key**: `root` via `C:\Users\vince\.ssh\id_ed25519`
* **Root Directory**: `/var/www/tokokurameh`
* **API Service**: `tokokurameh-api` (systemd)
* **Database**: `tokokurameh-mysql` (Docker)
* **Public Domain**: `https://api.klampisdepo.com`
