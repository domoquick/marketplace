## Goal

Give an AI coding assistant the minimal, high-value information to be productive in this repository: the big-picture architecture, developer workflows, project-specific conventions, key files to change, and concrete examples of common edits.

## Quick architecture summary

- The codebase runs as a set of Docker services (see `docker-compose.yml` / `docker-compose.prod.yml`). The main pieces:
  - `app/` : Symfony application (exposed on port 8000 inside the compose network).
  - `db` : MySQL (data persisted under `marketplace/data/mysql`).
  - `redis` + `redis-commander` : Redis cache and UI (data in `marketplace/data/redis`).
  - `n8n` : automation workflows (basic auth enabled via `N8N_USER` / `N8N_PASSWORD`).
  - `ollama` : local LLM runtime (models and state under `marketplace/ollama`).
  - `docs` : MkDocs site (source in `marketplace/docs`, served on port 3000).
  - `caddy` : reverse proxy and host mapping (routes defined in `Caddyfile`).

The local dev experience relies on mapping hostnames to 127.0.0.1 (see `Caddyfile` and `setup_dev.ps1`). Containers share a `backend` Docker network.

## Where to start (fast paths)

- Start the full environment (from repo root):

```bash
docker compose up -d
```

- On Windows the project provides `setup_dev.ps1` which prepares WSL, copies `.env.example` and starts Docker via WSL. It also suggests updating the Windows hosts file to map the dev hostnames.

- Read the live routing rules in `Caddyfile` to understand how hostnames map to services (e.g. `app.marketplace.dev -> app:8000`, `docs.marketplace.dev -> docs:3000`).

## Build, deploy and CI notes

- Production deploy (manual): see `deploy.sh`. It rsyncs the repo to the remote host and runs `docker compose -f docker-compose.prod.yml up -d --build` on the server.
- GitHub Actions (CI/CD): `.github/workflows/deploy.yml` builds a Docker image, saves `image.tar`, SCPs it to the server and runs `docker load` + `docker compose -f docker-compose.prod.yml up -d --build`. Important repository secrets used: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, `PROD_HOST`, `PROD_USER`, `PROD_SSH_KEY`, `PROD_PATH`, `STAGING_PATH`.
- To trigger a remote production deploy locally you can run (on the server target):

```bash
docker compose -f docker-compose.prod.yml pull || true
docker compose -f docker-compose.prod.yml up -d --build
```

## Project-specific conventions and patterns

- Hosts & routing: dev relies on local DNS overrides. `setup_dev.ps1` will add `app.marketplace.dev`, `n8n.marketplace.dev`, `docs.marketplace.dev`, etc. to the Windows hosts file. Caddy uses these hostnames.
- Environment variables: the Compose files expect `.env` style variables. The repo mentions `.env` and `.env.prod` — keep secrets out of Git and use GitHub secrets for CI.
- Persistent data paths are under `marketplace/data/*` and `marketplace/ollama`. Large LLM model files should live in `marketplace/ollama` — avoid checking models into Git.
- LLM / agent integration: there is an agent template at `agents/mcp_template.json` that references `ollama` (model name `mistral-7b`). If you modify LLM config, update both `docker-compose.yml` and `agents/` templates.

## Files you will edit most often (and why)

- `app/` — Symfony app source and Dockerfile (app behavior, routes, API). Search for controllers and services here.
- `Caddyfile` — central place for hostname to service mapping and basic-auth settings used in staging/production.
- `docker-compose.yml` / `docker-compose.prod.yml` — add/remove services, change volumes/ports and env mappings.
- `marketplace/docs` — MkDocs docs. Useful to update developer docs and architecture notes.
- `agents/mcp_template.json` — example local agent config used for code analysis or LLM tasks.

## Small, concrete examples

- To add a new service `worker` that needs access to Redis and DB, add a `worker:` entry to `docker-compose.yml`, add `depends_on: [db, redis]`, and expose ports only if you need debugging.
- To change the dev hostname for the Symfony app, edit `Caddyfile` (e.g. `app.marketplace.dev`) and add the same hostname to your hosts file (or re-run `setup_dev.ps1`).
- To add a new environment variable consumed by the app, add it to your local `.env`, and mirror the change in `docker-compose.yml` under the `app` service's `environment` section.

## Troubleshooting / gotchas

- If containers won't start on Windows: ensure Docker Desktop uses WSL2 backend and the WSL distro `Ubuntu-22.04` is available (setup script expects that).
- Ports collisions: many services map host ports (3000, 5678, 8025, 8081/8082, 9999, 11434). If a port is already in use, update the `ports:` mapping in `docker-compose.yml`.
- Large LLM files: `marketplace/ollama` may grow large. Do not commit model binaries to Git. Use `.gitignore` and remote model download strategies when deploying to servers.

## Where to find documentation & records

- Developer docs: `marketplace/docs` (MkDocs); architecture overview is in `marketplace/docs/developer/architecture.md`.
- CI/CD pipeline: `.github/workflows/deploy.yml` and `deploy.sh`.
- Local agent templates: `agents/mcp_template.json`.

## If you need more context

- Look for runtime behavior in container logs (Dozzle is configured on `logs.marketplace.dev` in dev). For fast log checks: `docker compose logs -f app`.
- If an instruction needs clarification or a missing file is referenced, ask me which behavior you intend to change and I will point to the exact files and examples.

---

Please review these instructions and tell me if you'd like more detail in any area (example PRs, common search patterns inside `app/`, or unit-test hooks). I can iterate on ambiguous sections.
