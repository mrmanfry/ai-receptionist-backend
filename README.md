# Backend "Eco" - Google Cloud Functions

Questo progetto implementa un backend serverless su Google Cloud Functions che accetta richieste da Retell AI e restituisce una risposta "eco".

## 🚀 Opzioni di Deploy

### 1. **Deploy Automatico con GitHub Actions** ⭐ RACCOMANDATO
- Deploy automatico su ogni push al branch main
- Test automatici prima del deploy
- Integrazione nativa con GitHub

### 2. **Deploy con Google Cloud Build**
- Pipeline CI/CD nativa di Google Cloud
- Integrazione diretta con GCP

### 3. **Deploy Locale con Script Bash**
- Controllo completo del processo
- Deploy manuale quando necessario

### 4. **Infrastruttura come Codice con Terraform**
- Gestione completa dell'infrastruttura
- Versioning e rollback automatici

## 📁 Struttura del Progetto

```
ReceptionistAI/
├── main.py                    # Codice principale della Cloud Function
├── requirements.txt           # Dipendenze Python
├── .github/workflows/         # GitHub Actions workflows
│   └── deploy-gcp.yml        # Deploy automatico su GCP
├── cloudbuild.yaml            # Configurazione Google Cloud Build
├── deploy.sh                  # Script di deploy locale
├── terraform/                 # Configurazione Terraform
│   ├── main.tf               # Risorse principali
│   └── variables.tf          # Variabili configurabili
├── test-local-simple.py      # Test locali validati
└── README.md                  # Questa documentazione
```

## 🚀 Deploy Rapido

### Opzione 1: GitHub Actions (Automatico) ⭐ RACCOMANDATO

#### Setup Automatico (1 comando!)
```bash
# Rendi eseguibile lo script
chmod +x setup-github.sh

# Esegui il setup completo
./setup-github.sh [TUO_USERNAME] [NOME_REPO] [GCP_PROJECT_ID]

# Esempio:
./setup-github.sh mionome ai-receptionist-backend my-gcp-project-123
```

#### Setup Manuale
1. **Crea repository GitHub** (vuoto, senza inizializzazione)
2. **Configura i secrets GitHub**:
   - `GCP_SA_KEY`: Chiave service account GCP (JSON)
3. **Push al branch main** → Deploy automatico!

### Opzione 2: Script Locale

```bash
# Rendi eseguibile lo script
chmod +x deploy.sh

# Esegui il deploy
./deploy.sh
```

### Opzione 3: Terraform

```bash
cd terraform
terraform init
terraform plan -var="project_id=YOUR_PROJECT_ID"
terraform apply -var="project_id=YOUR_PROJECT_ID"
```

## 🔧 Configurazione GitHub Actions

### 1. Crea un Service Account su GCP
```bash
gcloud iam service-accounts create github-actions \
  --display-name="GitHub Actions"
```

### 2. Assegna i permessi necessari
```bash
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:github-actions@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/cloudfunctions.developer"
```

### 3. Crea e scarica la chiave
```bash
gcloud iam service-accounts keys create key.json \
  --iam-account=github-actions@YOUR_PROJECT_ID.iam.gserviceaccount.com
```

### 4. Aggiungi il secret su GitHub
- Repository → Settings → Secrets and variables → Actions
- Nuovo repository secret: `GCP_SA_KEY`
- Valore: contenuto del file `key.json`

## 🧪 Test della Funzione

### Test Locale
```bash
python3 test-local-simple.py
```

### Test Post-Deploy
```bash
curl -X POST -H "Content-Type: application/json" \
-d '{"transcript": "questo è un test"}' \
[URL_DELLA_FUNZIONE]
```

## 📊 Monitoraggio

- **Log**: Google Cloud Functions Console
- **Metriche**: Cloud Monitoring
- **Deploy**: GitHub Actions o Cloud Build
- **Rollback**: Git revert o Terraform

## 🔒 Sicurezza

- **Autenticazione**: Disabilitata per Retell AI
- **Regione**: europe-west1 (GDPR compliant)
- **IAM**: Principio del minimo privilegio
- **Secrets**: Gestiti tramite GitHub Secrets

## 🚀 Prossimi Passi

1. **Configura GitHub Actions** con i secrets GCP
2. **Push al branch main** per deploy automatico
3. **Testa l'endpoint** con curl
4. **Integra con Retell AI** usando l'URL generato

## 📞 Supporto

- **Issues**: GitHub Issues
- **Documentazione**: Questo README
- **Workflows**: `.github/workflows/`
- **Script**: `deploy.sh` e `terraform/`

---

**🎉 Deploy automatico configurato! Push al main per deployare! 🎉**
