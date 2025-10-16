#!/usr/bin/env bash
set -euo pipefail
# Usage: ./deploy.sh [staging|prod]
ENV=${1:-prod}
echo "[deploy] environment: $ENV"

if [ "$ENV" = "staging" ]; then
  TARGET_DIR=/home/ubuntu/staging/marketplace
else
  TARGET_DIR=/home/ubuntu/prod/marketplace
fi

SSH_USER=ubuntu
SSH_HOST=${PROD_HOST:-85.214.184.58}

echo "[deploy] connecting to $SSH_USER@$SSH_HOST"
ssh -o StrictHostKeyChecking=no ${SSH_USER}@${SSH_HOST} "mkdir -p ${TARGET_DIR}"

echo "🚀 Lancement du déploiement Marketplace"

# Création du dossier app si absent
if [ ! -d "./app" ]; then
  echo "➡️ Création du dossier app/"
  mkdir -p app
fi

# ⚠️ Ces lignes ne seront utiles qu'avant la première historisation
if [ ! -f "./app/composer.json" ]; then
  echo "➡️ Initialisation d’un squelette Symfony..."
  docker compose run --rm symfony symfony new --version=6.4 --webapp .
fi

echo "[deploy] syncing files to remote"
rsync -azh --exclude .git --exclude marketplace/data --exclude marketplace/ollama/models ./ ${SSH_USER}@${SSH_HOST}:${TARGET_DIR}/

echo "[deploy] running remote deploy script"
ssh ${SSH_USER}@${SSH_HOST} "cd ${TARGET_DIR} && docker compose -f docker-compose.prod.yml pull && docker compose -f docker-compose.prod.yml up -d --build"

echo "[deploy] done.\n"

echo "✅ Marketplace en cours d’exécution sur http://app.marketplace.dev"

# AFTER FIRST HISTORISATION:
# If you committed your real Symfony project to app/, edit app/Dockerfile and comment
# the two RUN lines that auto-initialize a symfony skeleton, and also comment the
# initialization block in any deploy scripts to avoid accidental re-generation.
