# Agency Self-Hosted Docker Compose Stack — GlitchTip, Uptime Kuma, SerpBear, Changedetection & PrivateBin

[![Validate Compose & Scripts](https://github.com/Appforge-Solution/agency-self-hosted-stack/actions/workflows/ci.yml/badge.svg)](https://github.com/Appforge-Solution/agency-self-hosted-stack/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Security-minded Docker Compose stack for software agencies and engineering teams that want to own their **error tracking, uptime monitoring, SEO rank tracking, competitor/page change monitoring, and zero-knowledge secret sharing** on a single modest VPS. See [llms.txt](llms.txt) for a concise AI-agent reference.

> Note: `changedetection`'s headless Chromium/Playwright browser sidecar enables `SYS_ADMIN` by default for Chromium sandboxing; isolate it or omit the Playwright container if you only need plain HTTP checks.

## Included Services

| Service | Purpose | Default Local Bind | Image |
|---|---|---:|---|
| **[GlitchTip](./glitchtip/)** | Open-source Sentry-compatible error & performance tracking (with Postgres 18 + Valkey 9 + auto-migrations) | `127.0.0.1:8000` | `glitchtip/glitchtip:6` |
| **[Uptime Kuma](./uptime-kuma/)** | HTTP/TCP/SSL/DNS uptime monitoring & public status pages | `127.0.0.1:3001` | `louislam/uptime-kuma:2` |
| **[SerpBear](./serpbear/)** | Self-hosted Google keyword rank tracker with Search Console integration | `127.0.0.1:3000` | `towfiqi/serpbear:3.1.2` |
| **[Changedetection.io](./changedetection/)** | Automated web page & pricing/compliance diff monitor with headless Chrome | `127.0.0.1:5000` | `ghcr.io/dgtlmoon/changedetection.io:0.71` + `dgtlmoon/sockpuppetbrowser:0.0.5` |
| **[PrivateBin](./privatebin/)** | Zero-knowledge encrypted pastebin for sharing credentials and `.env` secrets with clients | `127.0.0.1:8080` | `privatebin/nginx-fpm-alpine:2.1.1` |

## Security-First Defaults

- **Pinned image versions** (no `:latest` or untagged images): upgrades are deliberate. Bump the tag in the service's `compose.yml`, read the upstream release notes, back up the volume, then `docker compose pull && docker compose up -d`.
- **Localhost-only port bindings** (`127.0.0.1:${PORT}`) so every app sits behind your TLS reverse proxy (Caddy, Nginx, Ploi, Laravel Forge, or Coolify).
- **Mandatory secret guards** (`${VAR:?...}`) so Compose refuses to start with empty passwords or secret keys.
- **Database auth hardened** (no `POSTGRES_HOST_AUTH_METHOD=trust`, explicit healthchecks before migrations and workers start).
- **Search-engine isolation** (`X-Robots-Tag: noindex, nofollow, noarchive` in the reverse-proxy example so internal tooling never leaks into Google).

## Quick Start (Any Service)

Install the companion AI Agent Skill (`skills.sh`, Codex, Claude Code):

```bash
npx skills add Appforge-Solution/agency-self-hosted-stack
```

```bash
cd glitchtip
cp .env.example .env

# Generate strong secrets
openssl rand -hex 24   # -> POSTGRES_PASSWORD
openssl rand -hex 32   # -> GLITCHTIP_SECRET_KEY

# Edit .env with your domain and SMTP credentials, then start:
docker compose up -d
```

Or use the included deploy helper on Ploi / Forge / bare VPS:

```bash
./scripts/deploy.sh glitchtip
./scripts/deploy.sh uptime-kuma
```

### Reverse Proxy Setup

Ready-to-copy templates are included under [`reverse-proxy/`](./reverse-proxy/):
- [`reverse-proxy/Caddyfile.example`](./reverse-proxy/Caddyfile.example) (automatic HTTPS in 20 lines)
- [`reverse-proxy/nginx-site.conf.example`](./reverse-proxy/nginx-site.conf.example) (Nginx / Ploi / Forge with WebSocket headers and `X-Robots-Tag: noindex`)

### Validate Locally

```bash
./scripts/validate.sh
```

## License

MIT — Maintained by [AppForge Solution Kft.](https://appforge.hu) (custom enterprise software, DevOps, and production AI engineering in Budapest & the EU).
