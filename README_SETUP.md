# Marketplace - Full Pack (with preinstalled placeholder Symfony app)

## Prérequis (Windows)
- Windows 11 recommandé
- WSL2 avec Ubuntu 22.04
- Docker Desktop (enable WSL integration)
- Git for Windows
- Visual Studio Code (ou autre IDE)

## Étapes pour un nouveau collaborateur
1. Installer WSL2 + Ubuntu-22.04: `wsl --install -d Ubuntu-22.04`
2. Installer Docker Desktop et activer WSL Integration.
3. Lancer Ubuntu (WSL), puis :
   - `sudo apt update && sudo apt install -y git rsync`
4. Cloner le dépôt :
   - `git clone git@github.com:domoquick/marketplace.git`
   - `cd marketplace`
5. Copier les exemples d'env :
   - `cp .env.example .env`
6. Ajouter les entrées hosts (Windows file):
   - edit `C:\Windows\System32\drivers\etc\hosts` and add lines like:
     `127.0.0.1 app.marketplace.dev`
7. Lancer :
   - `docker compose up -d`
8. Accéder aux services :
   - http://app.marketplace.dev, http://docs.marketplace.dev, http://n8n.marketplace.dev

## CI/CD
- Configure GitHub secrets: PROD_SSH_KEY, PROD_HOST, PROD_USER, DOCKERHUB_USERNAME, DOCKERHUB_TOKEN, PROD_PATH, STAGING_PATH
- Branches: `staging` -> staging deploy, `main` -> production deploy.

## Important: after first historization (first git commit)
1. Commit the code in `app/` to your Git remote (e.g. GitHub).
2. Edit `app/Dockerfile` and comment out the two RUN lines that initialize a skeleton:
   ```
   # RUN if [ ! -f composer.json ]; then symfony new --version=6.4 --webapp .; fi || true
   # RUN if [ -f composer.json ]; then composer install --no-interaction || true; fi
   ```
3. Edit `deploy.sh` and comment the auto-init block if present to avoid overwriting.
