- tu développes sous Windows,
- ton serveur de production est Ubuntu,
- et tu veux une intégration fluide avec GitHub (code + CI/CD + déploiement auto).

# configuration en conséquence :
compatibilité Windows + WSL2 + Docker Desktop,
et ajout complet de la configuration GitHub (SSH, tokens, workflow).

🔹 Environnement
- Machine de développement	Windows 10/11 + WSL2 (Ubuntu 22.04 recommandé)
- Serveur de production	Ubuntu 22.04 – IP : 85.214.184.58
- Nom de domaine	domoquick.com
- Nom du projet GitHub	domoquick/marketplace

- Nom local	marketplace.dev
- Reverse proxy	Caddy
- CI/CD	GitHub Actions
- IA locale	Ollama + modèle Mistral 7B
- Automatisation	n8n
- Documentation	MkDocs + Material

#
# 🧰 2️⃣ Installation sur un poste Windows vierge
## ⚙️ Étape 1 : Installer les outils système
| Outil | Rôle | Installation |
|-------|------|-------------|
| Windows Subsystem for Linux (WSL2) | Environnement Linux sous Windows | `wsl --install -d Ubuntu-22.04` |
| Docker Desktop pour Windows | Gestion Docker + intégration WSL | [Télécharger ici](https://www.docker.com/products/docker-desktop) |
| Git pour Windows | Gestion du code | [git-scm.com](https://git-scm.com) |
| Visual Studio Code | IDE | [code.visualstudio.com](https://code.visualstudio.com) |
| Node.js (LTS) | Outils front/docs | [nodejs.org](https://nodejs.org) |
| Python 3 + pip | Génération documentation | via WSL : `sudo apt install python3 python3-pip` |
| Composer (optionnel) | PHP manager | via WSL : `sudo apt install composer` |

👉 Une fois Docker Desktop installé, activer l’intégration avec ta distribution WSL (Paramètres → Resources → WSL Integration → cocher “Ubuntu-22.04”).

# 🔐 3️⃣ Authentification GitHub complète
A. Créer une clé SSH dans WSL
ssh-keygen -t ed25519 -C "ton_email@example.com"
cat ~/.ssh/id_ed25519.pub


→ Copie la clé publique dans ton GitHub :
Settings → SSH and GPG keys → New SSH key

Vérifie la connexion :

ssh -T git@github.com

B. Cloner ton dépôt
git clone git@github.com:domoquick/marketplace.git
cd marketplace

C. Créer un Personal Access Token (PAT)

GitHub → Settings → Developer settings → Personal access tokens → Fine-grained tokens

Accorder l’accès à ton repo marketplace

Cocher :

Contents: read/write

Workflows: read/write

Actions: read/write

Copier la clé (tu la mettras dans GitHub Secrets plus bas)

# 🧩 4️⃣ Variables d’environnement (.env)
## 🧩 4️⃣ Variables d’environnement

### `.env` (local)

```env
APP_ENV=dev
PROJECT_DOMAIN=marketplace.dev

MYSQL_DATABASE=marketplace
MYSQL_USER=symfony
MYSQL_PASSWORD=symfony

REDIS_URL=redis://redis:6379
MAILER_DSN=smtp://mailhog:1025
N8N_USER=admin
N8N_PASSWORD=changeme
```
### `.env.prod` (prod)
```env.prod
APP_ENV=prod
PROJECT_DOMAIN=domoquick.com

MYSQL_DATABASE=marketplace
MYSQL_USER=marketplace
MYSQL_PASSWORD=<mot_de_passe_secure>

REDIS_URL=redis://redis:6379
MAILER_DSN=smtp://mailhog:1025
N8N_USER=admin
N8N_PASSWORD=<mot_de_passe_admin>
```
# 🌐 5️⃣ Résolution DNS locale (Windows)

Dans ton fichier C:\Windows\System32\drivers\etc\hosts :
```
127.0.0.1 app.marketplace.dev
127.0.0.1 db.marketplace.dev
127.0.0.1 redis.marketplace.dev
127.0.0.1 n8n.marketplace.dev
127.0.0.1 docs.marketplace.dev
127.0.0.1 ollama.marketplace.dev
127.0.0.1 mail.marketplace.dev
127.0.0.1 logs.marketplace.dev
```
# 🐳 6️⃣ Lancement du projet local

Dans ton WSL (Ubuntu) :

cd ~/marketplace
docker compose up -d


Vérifie ensuite dans Docker Desktop → onglet Containers que tout est vert ✅.

Accès aux services :

Service	URL
Symfony	http://app.marketplace.dev

phpMyAdmin	http://db.marketplace.dev

Redis Commander	http://redis.marketplace.dev

n8n	http://n8n.marketplace.dev

MkDocs	http://docs.marketplace.dev

Ollama	http://ollama.marketplace.dev

MailHog	http://mail.marketplace.dev

Dozzle	http://logs.marketplace.dev
# 🧾 7️⃣ Configuration GitHub Actions CI/CD

Dans ton dépôt GitHub, crée un secret :
Settings → Secrets and variables → Actions → New repository secret

| Nom du secret | Contenu |
|---------------|---------|
| PROD_SSH_KEY | contenu de ta clé privée (RSA/ed25519) |
| PROD_HOST | 85.214.184.58 |
| PROD_USER | ubuntu |
| DOCKERHUB_USERNAME | ton identifiant Docker Hub |
| DOCKERHUB_TOKEN | ton token Docker Hub |
| GITHUB_TOKEN | ton PAT généré précédemment |


# ⚙️ 8️⃣ Déploiement de production
A. Sur le serveur Ubuntu

Installer Docker + Docker Compose

Cloner le projet :

git clone https://github.com/domoquick/marketplace.git
cd marketplace
cp .env.prod.example .env.prod


Exécuter :

bash deploy.sh

B. Automatique via GitHub Actions

À chaque push sur main, le workflow :

Build les images

Teste l’application

Déploie sur 85.214.184.58 via SSH

Redémarre les conteneurs

# 🧠 9️⃣ Services IA / Automatisation

| Service | Description | Local | Prod |
|---------|------------|-------|------|
| Ollama (Mistral 7B) | IA locale | ollama.marketplace.dev | ollama.domoquick.com |
| n8n | Automatisation GitHub/docs | n8n.marketplace.dev | n8n.domoquick.com |
| MkDocs + Material | Documentation générée via n8n | docs.marketplace.dev | docs.domoquick.com |

# 📜 10️⃣ Étapes d’installation pour un nouveau collaborateur

Installer WSL2 + Ubuntu

wsl --install -d Ubuntu-22.04


Installer Docker Desktop + Git + VS Code

Configurer l’intégration WSL

Cloner le dépôt GitHub

Créer .env à partir de .env.example

Lancer le projet :

docker compose up -d


Vérifier les URLs locales

Commencer le développement Symfony

Push sur feature/... branches

Merge → CI/CD GitHub → Déploiement auto sur prod

### ✅ Résumé final
| Côté | Stack | Particularités |
|------|-------|----------------|
| 🧑‍💻 Dev (Windows) | WSL2 + Docker Desktop | URLs *.marketplace.dev, 100 % local |
| 🧠 IA | Ollama + Mistral local | future compatibilité Claude |
| 🧱 Prod (Ubuntu) | Docker + Caddy + GitHub Actions | HTTPS auto *.domoquick.com |
| 🔒 Sécurité | SSH GitHub + Secrets CI/CD | aucun token stocké en clair |
| 📦 Persistance | volumes MySQL, Redis, n8n | synchro auto |

Voici le guide exact, étape par étape, pour démarrer ton environnement marketplace sous Windows + WSL2 + Docker Desktop, avec staging et production bien isolés.

# 🧰 1️⃣ Prérequis Windows

Vérifie que tout est installé :

## 🧰 Vérification des outils requis

| Outil                  | Vérification                                       | Lien si manquant |
|------------------------|----------------------------------------------------|------------------|
| **WSL2 (Ubuntu 22.04)** | `wsl -l -v` → doit montrer **Ubuntu-22.04 (Version 2)** | [Guide Microsoft](https://learn.microsoft.com/fr-fr/windows/wsl/install) |
| **Docker Desktop**      | Icône baleine bleue dans la barre système          | [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop) |
| **Git**                 | `git --version`                                   | [git-scm.com/download/win](https://git-scm.com/download/win) |
| **Visual Studio Code**  | `code` dans le terminal                           | [code.visualstudio.com](https://code.visualstudio.com) |
| **Node.js (LTS)**       | `node -v`                                         | [nodejs.org](https://nodejs.org) |
| **Python 3 + pip**      | `python3 --version`                               | via WSL : `sudo apt install python3 python3-pip` |


## ⚙️ 2️⃣ Premier démarrage du poste (WSL2)

Ouvre PowerShell en mode admin et exécute :

wsl --install -d Ubuntu-22.04


Une fois Ubuntu installé :
```
sudo apt update && sudo apt upgrade -y
sudo apt install git curl unzip python3 python3-pip docker-compose -y
```
## 🐳 3️⃣ Préparer l’environnement Docker Desktop

Lance Docker Desktop depuis Windows.

Ouvre Settings → Resources → WSL Integration.

Active “Enable integration with my default WSL distro (Ubuntu-22.04)”.

Redémarre Docker Desktop.

### 🧱 4️⃣ Récupération du projet

Dans ton terminal WSL (Ubuntu) :

cd ~
git clone git@github.com:domoquick/marketplace.git
cd marketplace


- Décompresse le zip que je t’ai généré dans ce dossier, il doit contenir :
```
docker-compose.yml
docker-compose.prod.yml
Caddyfile
deploy.sh
.github/
agents/
n8n_export.json
mkdocs.yml
.env.example
.env.prod.example
README_SETUP.md
```
🔐 5️⃣ Configurer ton environnement local

Crée ton fichier .env à partir du modèle :

cp .env.example .env


Ouvre-le avec VS Code :

code .env

```
Et adapte si nécessaire (par ex. mot de passe MySQL ou identifiants n8n).
```
## 🌐 6️⃣ Définir les URLs locales

Ouvre sur Windows :

C:\Windows\System32\drivers\etc\hosts


Ajoute en bas :
```
127.0.0.1 app.marketplace.dev
127.0.0.1 db.marketplace.dev
127.0.0.1 redis.marketplace.dev
127.0.0.1 n8n.marketplace.dev
127.0.0.1 docs.marketplace.dev
127.0.0.1 ollama.marketplace.dev
127.0.0.1 mail.marketplace.dev
127.0.0.1 logs.marketplace.dev
```

💡 Tu peux le faire avec VS Code (exécuté en admin).

🚀 7️⃣ Lancer l’environnement de développement

Dans ton terminal WSL :

cd ~/marketplace
docker compose up -d


✅ Vérifie les conteneurs :

docker ps


Tu devrais voir :
```
m_app
m_db
m_redis
m_n8n
m_docs
m_ollama
m_mailhog
m_dozzle
m_caddy
```
🌍 8️⃣ Accès aux services locaux
Service	URL
Symfony	http://app.marketplace.dev

phpMyAdmin	http://db.marketplace.dev

Redis Commander	http://redis.marketplace.dev

n8n	http://n8n.marketplace.dev

MkDocs	http://docs.marketplace.dev

Ollama	http://ollama.marketplace.dev

MailHog	http://mail.marketplace.dev

Dozzle	http://logs.marketplace.dev
## 🧠 9️⃣ Charger le modèle Mistral (IA locale)

Une seule fois :

docker exec -it m_ollama ollama pull mistral


Puis vérifie :

docker exec -it m_ollama ollama list


Tu devrais voir :

mistral:latest

# 🔧 🔄 10️⃣ Synchronisation GitHub (staging/prod)
A. Pour staging :

Crée une branche :

git checkout -b staging
git push origin staging


Tout commit sur staging → déploiement automatique sur :

https://staging.domoquick.com

B. Pour production :

Merge ta feature :
```
git checkout main
git merge staging
git push origin main
```

→ déploiement automatique sur :

https://domoquick.com

## 🧾 11️⃣ Déploiement manuel (optionnel)

Sur ton serveur Ubuntu :
```
cd ~/marketplace
bash deploy.sh staging   # ou
bash deploy.sh prod
```
## 🧩 12️⃣ Premier test global

Va sur http://app.marketplace.dev

Connecte-toi à phpMyAdmin : symfony / symfony

Va sur http://docs.marketplace.dev
 pour la doc MkDocs

Teste n8n sur http://n8n.marketplace.dev

Lance un test IA :

curl http://ollama.marketplace.dev/api/generate -d '{"model":"mistral","prompt":"Bonjour"}'

## ✅ 13️⃣ Résumé
| Étape | Action | Fait |
|-------|--------|------|
| 🧰 Prérequis | WSL2, Docker Desktop, Git, VS Code | ✅ |
| 🧱 Projet | Clone + décompression ZIP | ✅ |
| ⚙️ Config | .env, hosts Windows | ✅ |
| 🐳 Docker | docker compose up -d | ✅ |
| 🌍 URLs locales | *.marketplace.dev | ✅ |
| 🧠 IA | Ollama + Mistral | ✅ |
| 🔄 CI/CD | GitHub → staging/prod | ✅ |


##
# Script PowerShell automatisé (setup_dev.ps1) — idéal pour tes collaborateurs Windows.
Il installe tout ce qu’il faut, configure WSL, prépare Docker, clone le projet, crée les fichiers .env, ajoute les entrées hosts et lance le projet.

💡 Comment l’utiliser

Copie ce script dans marketplace/setup_dev.ps1

Clique droit dessus → “Exécuter avec PowerShell (admin)”

Laisse-le travailler (installation automatique WSL2, Docker, apt, fichiers .env, hosts…)

Quand tout est vert ✅ :

ton projet est prêt,

les conteneurs sont lancés,

tu peux coder immédiatement.

🧾 Ce que fait le script
```
✅ Vérifie WSL2, Docker Desktop et Git
✅ Installe les dépendances Linux dans WSL
✅ Clone ton repo GitHub
✅ Ajoute les entrées DNS locales
✅ Copie .env.example → .env
✅ Lance docker compose up -d
✅ Affiche les URLs locales
```

# Voici le détail complet service par service :

1️⃣ MySQL (db)

Volume local : ./marketplace/data/mysql:/var/lib/mysql

But :

Conserver toutes les bases de données et tables.

Éviter de perdre les données si le conteneur est recréé ou mis à jour.

2️⃣ Redis (redis)

Volume local : ./marketplace/data/redis:/data

But :

Conserver les clés et données persistantes dans Redis.

Bien que Redis soit souvent utilisé pour du cache, ici on veut garder les données critiques entre redémarrages.

3️⃣ n8n

Volume local : ./marketplace/n8n:/home/node/.n8n

But :

Sauvegarder les workflows créés.

Préserver les données des triggers et des historiques.

4️⃣ Ollama

Volume local : ./marketplace/ollama:/root/.ollama

But :

Stocker les modèles téléchargés (ex. Mistral 7B).

Sauvegarder les logs et configurations locales.

Évite de re-télécharger de gros modèles à chaque rebuild.

5️⃣ Caddy

Volumes Docker :

caddy_data:/data

caddy_config:/config

But :

Sauvegarder les certificats SSL générés automatiquement.

Conserver la configuration active et les logs de Caddy.

6️⃣ Dozzle

Volume : /var/run/docker.sock:/var/run/docker.sock (bind mount)

But :

Ne pas vraiment “persister” des données, mais Dozzle lit les logs en direct depuis Docker pour affichage.

7️⃣ MailHog

Pas de volume persistant défini

Conséquence :

Les emails sont volatils et disparaissent si le conteneur est recréé.

Suffisant pour un environnement de dev/testing.

⚖️ Résumé visuel des volumes persistants
| Service | Volume persistant | Données sauvegardées |
|---------|-----------------|--------------------|
| MySQL | ./marketplace/data/mysql | Bases de données |
| Redis | ./marketplace/data/redis | Clés/données persistantes |
| n8n | ./marketplace/n8n | Workflows & historiques |
| Ollama | ./marketplace/ollama | Modèles IA, config, logs |
| Caddy | caddy_data, caddy_config | Certificats SSL, configuration |

💡 Conseil : tu peux facilement sauvegarder/restaurer ces volumes via docker cp ou docker volume si tu veux migrer l’environnement ou faire un backup avant une mise à jour.