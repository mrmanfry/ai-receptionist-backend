# 🚀 Guida Completa: Setup GitHub + Deploy Automatico GCP

## 🎯 Obiettivo
Configurare un repository GitHub che si connetta automaticamente a Google Cloud Platform per deploy automatici su ogni push.

## 📋 Prerequisiti
- ✅ Account GitHub
- ✅ Account Google Cloud Platform
- ✅ Progetto GCP creato
- ✅ Google Cloud SDK installato localmente

## 🔧 Fase 1: Creazione Repository GitHub

### 1.1 Crea un nuovo repository su GitHub
1. Vai su [GitHub.com](https://github.com)
2. Clicca "New repository"
3. **Repository name**: `ai-receptionist-backend`
4. **Description**: Backend serverless per AI Receptionist su Google Cloud Functions
5. **Visibility**: Public o Private (a tua scelta)
6. **Initialize**: ❌ **NON** aggiungere README, .gitignore o licenza
7. Clicca "Create repository"

### 1.2 Aggiungi il remote al tuo progetto esistente
```bash
# Dalla directory del progetto (ReceptionistAI)
git remote add origin https://github.com/TUO_USERNAME/ai-receptionist-backend.git

# Verifica il remote
git remote -v
```

### 1.3 Push diretto del codice
```bash
# Push di tutto il codice al repository GitHub
git push -u origin main
```

## 🔧 Fase 2: Configurazione Google Cloud Platform

### 2.1 Crea un Service Account per GitHub Actions
```bash
# Sostituisci YOUR_PROJECT_ID con l'ID del tuo progetto GCP
gcloud iam service-accounts create github-actions \
  --display-name="GitHub Actions" \
  --project=YOUR_PROJECT_ID
```

### 2.2 Assegna i permessi necessari
```bash
# Permesso per deployare Cloud Functions
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:github-actions@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/cloudfunctions.developer"

# Permesso per Cloud Build
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:github-actions@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/cloudbuild.builds.builder"

# Permesso per Storage (per il codice sorgente)
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:github-actions@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/storage.admin"
```

### 2.3 Crea e scarica la chiave del Service Account
```bash
gcloud iam service-accounts keys create key.json \
  --iam-account=github-actions@YOUR_PROJECT_ID.iam.gserviceaccount.com
```

### 2.4 Abilita le API necessarie
```bash
gcloud services enable cloudfunctions.googleapis.com
gcloud services enable cloudbuild.googleapis.com
gcloud services enable artifactregistry.googleapis.com
```

## 🔧 Fase 3: Configurazione GitHub Secrets

### 3.1 Vai alle impostazioni del repository
1. Nel tuo repository GitHub
2. Clicca su "Settings" (tab)
3. Nel menu laterale, clicca "Secrets and variables" → "Actions"

### 3.2 Aggiungi il secret GCP_SA_KEY
1. Clicca "New repository secret"
2. **Name**: `GCP_SA_KEY`
3. **Value**: Copia tutto il contenuto del file `key.json`
4. Clicca "Add secret"

## 🔧 Fase 4: Deploy Automatico Attivato!

### 4.1 Il deploy si avvia automaticamente
- Dopo il push, GitHub Actions si attiva automaticamente
- Vai su GitHub → Repository → Tab "Actions"
- Dovresti vedere un workflow "Deploy to Google Cloud Functions" in esecuzione

### 4.2 Verifica il deploy
1. Clicca sul workflow per vedere i dettagli
2. Verifica che tutti gli step siano completati con ✅
3. Il deploy richiede 2-3 minuti

## 🔧 Fase 5: Verifica e Test

### 5.1 Controlla i log di deploy
- GitHub Actions → Workflow → Job "Deploy to GCP"
- Verifica che tutti i step siano completati con ✅

### 5.2 Ottieni l'URL della funzione
```bash
gcloud functions describe ai-receptionist-prototype-echo \
  --region=europe-west1 \
  --gen2 \
  --format="value(serviceConfig.uri)"
```

### 5.3 Testa la funzione
```bash
curl -X POST -H "Content-Type: application/json" \
-d '{"transcript": "test da GitHub"}' \
[URL_DELLA_FUNZIONE]
```

## 🔧 Fase 6: Integrazione con Retell AI

### 6.1 Copia l'URL della funzione
L'URL sarà simile a:
```
https://ai-receptionist-prototype-echo-XXXXX-ew.a.run.app
```

### 6.2 Inseriscilo in Retell AI
1. Vai su Retell AI
2. Configura il webhook con l'URL della funzione
3. Testa l'integrazione

## 🚀 Prossimi Deploy

### Deploy automatico
- **Ogni push al branch main** → Deploy automatico
- **Pull Request** → Test automatici (senza deploy)
- **Deploy manuale** → GitHub → Actions → "Run workflow"

### Modifiche al codice
1. Modifica i file localmente
2. Testa con `python3 test-local-simple.py`
3. Commit e push: `git add . && git commit -m "messaggio" && git push`
4. Deploy automatico in 2-3 minuti!

## 🔧 Troubleshooting

### Errore: "Permission denied"
- Verifica che il Service Account abbia i permessi corretti
- Controlla che le API siano abilitate

### Errore: "Function not found"
- Verifica che il nome della funzione sia corretto
- Controlla la regione nel workflow

### Deploy non si avvia
- Verifica che il secret `GCP_SA_KEY` sia configurato
- Controlla che il workflow sia nel branch corretto

## 📊 Monitoraggio

### GitHub Actions
- **Status**: Repository → Actions tab
- **Log**: Clicca su ogni workflow per dettagli

### Google Cloud
- **Functions**: Console GCP → Cloud Functions
- **Log**: Console GCP → Logging
- **Monitoring**: Console GCP → Monitoring

## 🎉 Risultato Finale

Dopo questa configurazione avrai:
- ✅ **Repository GitHub** con tutto il codice
- ✅ **Deploy automatico** su ogni push
- ✅ **Test automatici** prima del deploy
- ✅ **Integrazione completa** GitHub → GCP
- ✅ **Rollback automatico** con git revert
- ✅ **Monitoraggio completo** di deploy e performance

---

**🚀 Il tuo backend è ora completamente automatizzato! 🚀**

Ogni modifica al codice verrà automaticamente testata e deployata su Google Cloud Functions!
