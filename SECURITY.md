# Security Policy

## Reporting a Vulnerability

If you discover a misconfiguration or security issue in these templates, please email `balint@appforge.hu` rather than opening a public issue.

## Hardening Defaults Included

- All services bind to `127.0.0.1` by default (`BIND_HOST=127.0.0.1`) so containers are never exposed directly to the public internet without a TLS reverse proxy.
- Required secrets fail fast via Docker Compose `${VAR:?...}` interpolation.
- PostgreSQL runs with explicit password authentication (`POSTGRES_PASSWORD`) instead of `trust`.
- PrivateBin runs with `read_only: true`, `no-new-privileges:true`, and ephemeral `tmpfs` mounts.
- Reverse-proxy examples emit `X-Robots-Tag: noindex, nofollow, noarchive` so internal agency tools are never indexed by search engines.
