# Security Policy & Commit Boundaries

## Repository Visibility
This repository (`maozo233/antigravity-config`) is **public**. Treat every committed file and Git history entry as publicly visible.

## Commit Boundaries (Never Commit)
- Local environment files and private keys: `.env`, `.env.*` (only `.env.example` with empty placeholders may be committed), `*.pem`, `*.key`.
- Personal Antigravity runtime state, credentials, OAuth tokens, or device-specific settings (e.g. `~/.gemini/config/config.json`, plugin tokens, proxy credentials).
- Maintainer-only export/push tooling (`scripts/export.ps1`, `scripts/export.sh`, `skills/push-config/`).
- Personal email addresses, local absolute usernames/paths, or internal hostnames/IPs.

## Git Hygiene
- Use a GitHub noreply email (`*+username@users.noreply.github.com`) for all commits.
- Require explicit user confirmation before destructive commands (`rm -rf`, `git reset --hard`, force-push to `main`/`master`).

## Reporting a Vulnerability
If you discover a leaked credential or security issue in this repository, please rotate affected credentials immediately and report the issue privately to the maintainer via GitHub.
