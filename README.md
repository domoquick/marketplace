# marketplace

marketplace/
├── .env
├── .env.prod
├── docker-compose.yml
├── docker-compose.prod.yml
├── Caddyfile
├── deploy.sh
├── README.md
├── .gitignore
├── .github/
│   └── workflows/ci-cd.yml
├── agents/
│   └── symfony_optimizer.agent.json
├── n8n/
│   └── workflows/init_workflow.json
└── docs/
    ├── mkdocs.yml
    └── content/
        ├── index.md
        ├── getting-started.md
        └── developer/
            ├── architecture.md
            ├── integrations.md
            └── automation.md

# Marketplace Stack

## Démarrage

1. Extraire le zip :
unzip marketplace.zip
cd marketplace

2. Lancer les conteneurs :
docker compose up -d


3. Accéder aux services locaux :
- http://app.localhost → Symfony
- http://db.localhost → phpMyAdmin
- http://redis.localhost → Redis Commander
- http://n8n.localhost → n8n workflows
- http://docs.localhost → Documentation MkDocs
- http://mcp.localhost → MCP Daemon
- http://mail.localhost → MailHog
- http://logs.localhost → Dozzle

# Images Docker sur gitHub
https://loopbin.dev/tutos/partager-ses-images-dockers-sur-github/
## Authentification package github
echo $GITHUB_CRT_TOKEN | docker login ghcr.io -u <nom_utilisateur_github> --password-stdin
## Construction d'une image Docker
ghcr.io/<NOM_UTILISATEUR>/<NOM_IMAGE>:<VERSION_IMAGE>
docker build -t ghcr.io/corneilleedi/expresso-multistages-actions:2.0.0 -f Dockerfile.multistage .
## Push
docker push <TAG_IMAGE>
docker push ghcr.io/corneilleedi/expresso-multistages-actions:2.0.0
## Pull
docker pull ghcr.io/corneilleedi/expresso-multistages-actions:2.0.0
### variable en machine
export GITHUB_CRT_TOKEN=<votre_token>
### variable dans Docker
echo $GITHUB_CRT_TOKEN | docker login ghcr.io -u <nom_utilisateur_github> --password-stdin