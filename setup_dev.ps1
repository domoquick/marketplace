# ==========================================
# 🧰 Marketplace - Setup Dev Environment (Windows + WSL2)
# ==========================================

Write-Host "=== 🚀 Installation automatique de l'environnement Marketplace ===" -ForegroundColor Cyan

# --- Étape 1 : Vérification des prérequis Windows ---
Write-Host "`n[1/9] Vérification des prérequis..." -ForegroundColor Yellow

# Vérifie si WSL est installé
if (!(wsl --status 2>$null)) {
    Write-Host "WSL2 n'est pas installé. Installation en cours..." -ForegroundColor Cyan
    wsl --install -d Ubuntu-22.04
    Write-Host "➡️ Redémarre ton PC, puis relance ce script." -ForegroundColor Green
    exit
}

# Vérifie Docker Desktop
if (!(Get-Command "docker" -ErrorAction SilentlyContinue)) {
    Write-Host "Docker Desktop n'est pas installé." -ForegroundColor Red
    Write-Host "Télécharge et installe-le depuis : https://www.docker.com/products/docker-desktop"
    exit
}

# Vérifie Git
if (!(Get-Command "git" -ErrorAction SilentlyContinue)) {
    Write-Host "Git n'est pas installé." -ForegroundColor Red
    Write-Host "Télécharge-le ici : https://git-scm.com/download/win"
    exit
}

# --- Étape 2 : Vérifie si le projet existe déjà ---
$repoPath = "$env:USERPROFILE\marketplace"

Write-Host "`n[2/9] Vérification du projet local..." -ForegroundColor Yellow
if (!(Test-Path $repoPath)) {
    Write-Host "Le projet Marketplace n'est pas encore présent. Clonage depuis GitHub..." -ForegroundColor Cyan
    git clone https://github.com/domoquick/marketplace.git $repoPath
} else {
    Write-Host "➡️ Projet déjà présent dans : $repoPath" -ForegroundColor Green
}

# --- Étape 3 : Préparation WSL ---
Write-Host "`n[3/9] Préparation de l'environnement WSL..." -ForegroundColor Yellow
wsl -d Ubuntu-22.04 -- bash -ic "sudo apt update && sudo apt install -y git curl unzip python3 python3-pip docker-compose"

# --- Étape 4 : Ajout des entrées dans le fichier hosts ---
Write-Host "`n[4/9] Mise à jour du fichier hosts Windows..." -ForegroundColor Yellow

$hostsEntries = @"
127.0.0.1 app.marketplace.dev
127.0.0.1 db.marketplace.dev
127.0.0.1 redis.marketplace.dev
127.0.0.1 n8n.marketplace.dev
127.0.0.1 docs.marketplace.dev
127.0.0.1 ollama.marketplace.dev
127.0.0.1 mail.marketplace.dev
127.0.0.1 logs.marketplace.dev
"@

$hostsPath = "$env:SystemRoot\System32\drivers\etc\hosts"

if (!(Get-Content $hostsPath | Select-String "marketplace.dev")) {
    Write-Host "Ajout des entrées hosts..." -ForegroundColor Cyan
    Add-Content -Path $hostsPath -Value $hostsEntries
    Write-Host "✅ Entrées ajoutées avec succès !" -ForegroundColor Green
} else {
    Write-Host "➡️ Les entrées marketplace.dev existent déjà." -ForegroundColor Green
}

# --- Étape 5 : Création du fichier .env ---
Write-Host "`n[5/9] Création du fichier .env local..." -ForegroundColor Yellow

wsl -d Ubuntu-22.04 -- bash -ic "cd ~/marketplace && if [ ! -f .env ]; then cp .env.example .env; fi"

# --- Étape 6 : Démarrage Docker ---
Write-Host "`n[6/9] Lancement de Docker Desktop..." -ForegroundColor Yellow
Start-Process "Docker Desktop"
Start-Sleep -Seconds 15

# --- Étape 7 : Lancement du projet ---
Write-Host "`n[7/9] Démarrage du projet Docker..." -ForegroundColor Yellow
wsl -d Ubuntu-22.04 -- bash -ic "cd ~/marketplace && docker compose up -d"

# --- Étape 8 : Vérification ---
Write-Host "`n[8/9] Vérification des conteneurs actifs..." -ForegroundColor Yellow
wsl -d Ubuntu-22.04 -- bash -ic "docker ps"

# --- Étape 9 : Fin ---
Write-Host "`n[9/9] Installation terminée 🎉" -ForegroundColor Green
Write-Host "Tu peux maintenant accéder à :" -ForegroundColor Cyan
Write-Host "  ➜ http://app.marketplace.dev"
Write-Host "  ➜ http://n8n.marketplace.dev"
Write-Host "  ➜ http://docs.marketplace.dev"
Write-Host "  ➜ http://db.marketplace.dev"
Write-Host "  ➜ http://mail.marketplace.dev"
Write-Host "  ➜ http://logs.marketplace.dev"
Write-Host "`nBon développement ! 🚀" -ForegroundColor Green

Write-Host "🪪 Génération automatique des certificats SSL locaux..."
wsl bash -c "bash ./generate_certs.sh"
