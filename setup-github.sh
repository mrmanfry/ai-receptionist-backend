#!/bin/bash

# Script di setup automatico per GitHub + Google Cloud Platform
# Utilizzo: ./setup-github.sh [GITHUB_USERNAME] [GITHUB_REPO_NAME] [GCP_PROJECT_ID]

set -e

# Colori per output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funzione per logging
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Controlli preliminari
check_prerequisites() {
    log "Verificando prerequisiti..."
    
    # Controlla se git è installato
    if ! command -v git &> /dev/null; then
        error "Git non è installato. Installa Git prima di procedere."
    fi
    
    # Controlla se gcloud è installato
    if ! command -v gcloud &> /dev/null; then
        error "gcloud CLI non è installato. Installa Google Cloud SDK: https://cloud.google.com/sdk/docs/install"
    fi
    
    # Controlla se sei autenticato con gcloud
    if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q .; then
        error "Non sei autenticato con gcloud. Esegui: gcloud auth login"
    fi
    
    success "Prerequisiti verificati"
}

# Setup del repository GitHub
setup_github_repo() {
    local username=$1
    local repo_name=$2
    
    log "Configurando repository GitHub..."
    
    # Controlla se il remote esiste già
    if git remote get-url origin &> /dev/null; then
        warning "Remote 'origin' esiste già. Rimuovendo..."
        git remote remove origin
    fi
    
    # Aggiungi il remote
    git remote add origin "https://github.com/$username/$repo_name.git"
    
    # Verifica il remote
    log "Remote configurato:"
    git remote -v
    
    success "Repository GitHub configurato"
}

# Setup Google Cloud Platform
setup_gcp() {
    local project_id=$1
    
    log "Configurando Google Cloud Platform..."
    
    # Imposta il progetto attivo
    gcloud config set project "$project_id"
    
    # Crea Service Account per GitHub Actions
    log "Creando Service Account per GitHub Actions..."
    if ! gcloud iam service-accounts describe "github-actions@$project_id.iam.gserviceaccount.com" &> /dev/null; then
        gcloud iam service-accounts create github-actions \
            --display-name="GitHub Actions" \
            --project="$project_id"
        success "Service Account creato"
    else
        warning "Service Account esiste già"
    fi
    
    # Assegna i permessi necessari
    log "Assegnando permessi al Service Account..."
    
    # Permesso per Cloud Functions
    gcloud projects add-iam-policy-binding "$project_id" \
        --member="serviceAccount:github-actions@$project_id.iam.gserviceaccount.com" \
        --role="roles/cloudfunctions.developer" \
        --quiet
    
    # Permesso per Cloud Build
    gcloud projects add-iam-policy-binding "$project_id" \
        --member="serviceAccount:github-actions@$project_id.iam.gserviceaccount.com" \
        --role="roles/cloudbuild.builds.builder" \
        --quiet
    
    # Permesso per Storage
    gcloud projects add-iam-policy-binding "$project_id" \
        --member="serviceAccount:github-actions@$project_id.iam.gserviceaccount.com" \
        --role="roles/storage.admin" \
        --quiet
    
    success "Permessi assegnati"
    
    # Abilita le API necessarie
    log "Abilitando API necessarie..."
    gcloud services enable cloudfunctions.googleapis.com --quiet
    gcloud services enable cloudbuild.googleapis.com --quiet
    gcloud services enable artifactregistry.googleapis.com --quiet
    success "API abilitate"
    
    # Crea e scarica la chiave del Service Account
    log "Creando chiave del Service Account..."
    if [ -f "key.json" ]; then
        warning "File key.json esiste già. Rimuovendo..."
        rm key.json
    fi
    
    gcloud iam service-accounts keys create key.json \
        --iam-account="github-actions@$project_id.iam.gserviceaccount.com"
    
    success "Chiave del Service Account creata: key.json"
}

# Push al repository
push_to_github() {
    log "Push del codice al repository GitHub..."
    
    # Push del codice
    git push -u origin main
    
    success "Codice pushato su GitHub"
}

# Istruzioni finali
show_final_instructions() {
    local username=$1
    local repo_name=$2
    
    echo ""
    echo -e "${GREEN}🎉 SETUP COMPLETATO CON SUCCESSO! 🎉${NC}"
    echo ""
    echo "📋 Prossimi passi:"
    echo ""
    echo "1. 📁 Vai su GitHub: https://github.com/$username/$repo_name"
    echo ""
    echo "2. 🔐 Configura i secrets GitHub:"
    echo "   - Settings → Secrets and variables → Actions"
    echo "   - Nuovo repository secret: GCP_SA_KEY"
    echo "   - Valore: contenuto del file key.json"
    echo ""
    echo "3. 🚀 Il deploy si avvierà automaticamente!"
    echo "   - Vai su Actions tab per vedere il progresso"
    echo "   - Il deploy richiede 2-3 minuti"
    echo ""
    echo "4. 🔗 Dopo il deploy, ottieni l'URL della funzione:"
    echo "   gcloud functions describe ai-receptionist-prototype-echo \\"
    echo "     --region=europe-west1 --gen2 --format=\"value(serviceConfig.uri)\""
    echo ""
    echo "5. 🌐 Inserisci l'URL in Retell AI come endpoint webhook"
    echo ""
    echo "📁 File importanti:"
    echo "   - key.json: Chiave per GitHub Secrets (GCP_SA_KEY)"
    echo "   - .github/workflows/deploy-gcp.yml: Workflow automatico"
    echo ""
    echo "🔧 Per modifiche future:"
    echo "   git add . && git commit -m \"messaggio\" && git push"
    echo "   → Deploy automatico in 2-3 minuti!"
    echo ""
}

# Funzione principale
main() {
    local username=$1
    local repo_name=$2
    local project_id=$3
    
    # Controlli parametri
    if [ -z "$username" ] || [ -z "$repo_name" ] || [ -z "$project_id" ]; then
        echo "Utilizzo: $0 [GITHUB_USERNAME] [GITHUB_REPO_NAME] [GCP_PROJECT_ID]"
        echo ""
        echo "Esempio:"
        echo "  $0 mionome ai-receptionist-backend my-gcp-project-123"
        echo ""
        exit 1
    fi
    
    echo -e "${BLUE}"
    echo "🚀 Setup Automatico: GitHub + Google Cloud Platform"
    echo "=================================================="
    echo -e "${NC}"
    
    log "Parametri:"
    log "  GitHub Username: $username"
    log "  Repository Name: $repo_name"
    log "  GCP Project ID: $project_id"
    echo ""
    
    check_prerequisites
    setup_github_repo "$username" "$repo_name"
    setup_gcp "$project_id"
    push_to_github
    show_final_instructions "$username" "$repo_name"
}

# Esegui lo script
main "$@"
