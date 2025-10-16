# Certificats locaux (mkcert)

Ce dossier contient les certificats SSL pour le développement local (`.dev`).

## Génération des certificats

Exécuter (dans WSL2 ou macOS) :

```bash
sudo apt install libnss3-tools mkcert -y
mkcert -install
mkcert -cert-file ./certs/local-cert.pem -key-file ./certs/local-key.pem \
"app.marketplace.dev" "db.marketplace.dev" "redis.marketplace.dev" \
"n8n.marketplace.dev" "docs.marketplace.dev" "ollama.marketplace.dev" \
"mail.marketplace.dev" "logs.marketplace.dev" "marketplace.dev" \
"localhost" "127.0.0.1"
