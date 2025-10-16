#!/usr/bin/env bash
set -e

echo "🔒 Sécurisation du projet Marketplace..."

if [ ! -f "app/Dockerfile" ]; then
  echo "❌ Fichier app/Dockerfile introuvable !"
  exit 1
fi

# 1️⃣ Commente les lignes d'initialisation automatique
echo "➡️ Désactivation des RUN d'initialisation automatique dans app/Dockerfile..."
sed -i 's/^\(RUN if \[ ! -f composer.json \].*\)/# \1/' app/Dockerfile
sed -i 's/^\(RUN if \[ -f composer.json \].*\)/# \1/' app/Dockerfile

# 2️⃣ Vérifie que les lignes sont bien commentées
echo "🔍 Vérification..."
grep -E "^# RUN if" app/Dockerfile || {
  echo "⚠️ Attention : aucune ligne RUN commentée. Vérifie le contenu de app/Dockerfile."
}

# 3️⃣ Verrouille le fichier pour éviter toute modification accidentelle
chmod -w app/Dockerfile
echo "✅ Fichier app/Dockerfile commenté et verrouillé en écriture."

echo "🔐 Sécurisation terminée !"
echo "ℹ️ Pour déverrouiller ultérieurement : chmod +w app/Dockerfile"
