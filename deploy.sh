#!/bin/bash

# Script di deploy per Google Cloud Functions
# Utilizzo: ./deploy.sh [environment]

set -e

# Colori per output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configurazione
FUNCTION_NAME="ai-receptionist-prototype-echo"
REGION="europe-west1"
RUNTIME="python311"
MEMORY="256MB"
TIMEOUT="60s"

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
    
    # Controlla se gcloud è installato
    if ! command -v gcloud &> /dev/null; then
        error "gcloud CLI non è installato. Installa Google Cloud SDK: https://cloud.google.com/sdk/docs/install"
    fi
    
    # Controlla se sei autenticato
    if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q .; then
        error "Non sei autenticato con gcloud. Esegui: gcloud auth login"
    fi
    
    # Controlla se hai un progetto attivo
    if ! gcloud config get-value project &> /dev/null; then
        error "Nessun progetto GCP attivo. Imposta il progetto: gcloud config set project PROJECT_ID"
    fi
    
    success "Prerequisiti verificati"
}

# Test locali
run_tests() {
    log "Eseguendo test locali..."
    
    if ! python3 test-local-simple.py; then
        error "Test locali falliti. Correggi gli errori prima del deploy."
    fi
    
    success "Test locali superati"
}

# Deploy della funzione
deploy_function() {
    log "Deployando la funzione su Google Cloud Functions..."
    
    gcloud functions deploy $FUNCTION_NAME \
        --gen2 \
        --runtime=$RUNTIME \
        --region=$REGION \
        --source=. \
        --entry-point=handle_call \
        --trigger-http \
        --allow-unauthenticated \
        --memory=$MEMORY \
        --timeout=$TIMEOUT \
        --set-env-vars=ENVIRONMENT=production,LOG_LEVEL=INFO
        
    success "Funzione deployata con successo"
}

# Test della funzione deployata
test_function() {
    log "Testando la funzione deployata..."
    
    # Ottieni l'URL della funzione
    FUNCTION_URL=$(gcloud functions describe $FUNCTION_NAME --region=$REGION --gen2 --format="value(serviceConfig.uri)")
    
    if [ -z "$FUNCTION_URL" ]; then
        error "Impossibile ottenere l'URL della funzione"
    fi
    
    log "Function URL: $FUNCTION_URL"
    
    # Test con curl
    RESPONSE=$(curl -s -X POST -H "Content-Type: application/json" \
        -d '{"transcript": "test da script di deploy"}' \
        "$FUNCTION_URL")
    
    if echo "$RESPONSE" | grep -q "response_text"; then
        success "Test della funzione riuscito"
        log "Risposta: $RESPONSE"
    else
        warning "Test della funzione potrebbe essere fallito"
        log "Risposta: $RESPONSE"
    fi
    
    echo ""
    success "🎉 DEPLOY COMPLETATO CON SUCCESSO!"
    echo ""
    echo "📋 Informazioni:"
    echo "   Function Name: $FUNCTION_NAME"
    echo "   Region: $REGION"
    echo "   Runtime: $RUNTIME"
    echo "   URL: $FUNCTION_URL"
    echo ""
    echo "🔗 Prossimi passi:"
    echo "   1. Copia l'URL: $FUNCTION_URL"
    echo "   2. Inseriscilo in Retell AI come endpoint webhook"
    echo "   3. Testa l'integrazione completa"
    echo ""
}

# Funzione principale
main() {
    echo -e "${BLUE}"
    echo "🚀 Google Cloud Functions Deploy Script"
    echo "========================================"
    echo -e "${NC}"
    
    check_prerequisites
    run_tests
    deploy_function
    test_function
}

# Esegui lo script
main "$@"
