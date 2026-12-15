---
name: agency-self-hosted-stack
description: Deploy and harden a self-hosted Docker Compose observability and QA stack for software agencies — GlitchTip (Sentry-compatible error tracking), Uptime Kuma, SerpBear, Changedetection.io, and PrivateBin — with localhost-only bindings, mandatory secret validation, PostgreSQL password auth, and Caddy/Nginx reverse-proxy configs.
---

# Agency Self-Hosted Stack Skill

Use this skill when provisioning or hardening self-hosted agency operations tooling on a Linux VPS, Ploi, Laravel Forge, or Coolify.

## Included Services & Default Localhost Ports

| Service | Directory | Default Bind | Purpose |
|---|---|---|---|
| GlitchTip | `glitchtip/` | `127.0.0.1:8000` | Sentry-compatible error & performance tracking |
| Uptime Kuma | `uptime-kuma/` | `127.0.0.1:3001` | HTTP/SSL/TCP uptime monitoring & status pages |
| SerpBear | `serpbear/` | `127.0.0.1:3000` | Google keyword rank tracking + GSC sync |
| Changedetection.io | `changedetection/` | `127.0.0.1:5000` | Web page & competitor diff monitoring with Playwright Chrome |
| PrivateBin | `privatebin/` | `127.0.0.1:8080` | Zero-knowledge encrypted secret sharing |

## Deployment Workflow

1. Copy `<service>/.env.example` to `<service>/.env` and generate cryptographically random secrets (`openssl rand -hex 32`).
2. Never expose containers directly on `0.0.0.0` unless explicitly intended; keep `BIND_HOST=127.0.0.1` and terminate TLS in Caddy (`reverse-proxy/Caddyfile.example`) or Nginx (`reverse-proxy/nginx-site.conf.example`).
3. Ensure reverse proxies send `X-Robots-Tag: noindex, nofollow, noarchive` so internal agency tools are never indexed.
4. Validate all manifests before deploying:
   ```bash
   ./scripts/validate.sh
   ```
5. Deploy a service:
   ```bash
   ./scripts/deploy.sh glitchtip
   ```
