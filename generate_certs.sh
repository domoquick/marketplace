#!/usr/bin/env bash
set -e

echo "🪪 Installation de mkcert et génération des certificats locaux..."

sudo apt update && sudo apt install -y mkcert libnss3-tools

mkdir -p ./certs

mkcert -install

mkcert -cert-file ./certs/local-cert.pem -key-file ./certs/local-key.pem \
"app.marketplace.dev" "db.marketplace.dev" "redis.marketplace.dev" \
"n8n.marketplace.dev" "docs.marketplace.dev" "ollama.marketplace.dev" \
"mail.marketplace.dev" "logs.marketplace.dev" "marketplace.dev" \
"localhost" "127.0.0.1"

echo "✅ Certificats générés avec succès dans ./certs/"
