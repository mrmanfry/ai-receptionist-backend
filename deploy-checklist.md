# Checklist di Deploy - Backend "Eco" su Google Cloud Functions

## ✅ Pre-Deploy (Completato)
- [x] Codice Python validato localmente
- [x] Test unitari superati
- [x] File requirements.txt creato
- [x] Documentazione completa

## 🚀 Deploy su Google Cloud Platform

### Fase 1: Accesso e Preparazione
- [ ] Accedere alla [Google Cloud Console](https://console.cloud.google.com/)
- [ ] Selezionare il progetto corretto
- [ ] Verificare che Cloud Functions API sia abilitata

### Fase 2: Creazione della Cloud Function
- [ ] Navigare a Cloud Functions (ricerca in alto)
- [ ] Cliccare "CREA FUNZIONE" ("CREATE FUNCTION")

#### Configurazione Base
- [ ] **Ambiente**: 1ª generazione ("1st gen")
- [ ] **Nome funzione**: `ai-receptionist-prototype-echo`
- [ ] **Regione**: `europe-west1` (Belgio) o altra regione europea

#### Configurazione Trigger
- [ ] **Tipo di trigger**: HTTP
- [ ] **URL**: Copiare l'URL generato (servirà per Retell)
- [ ] **Autenticazione**: "Consenti chiamate non autenticate"
- [ ] Cliccare "SALVA" e "AVANTI"

#### Configurazione Codice
- [ ] **Runtime**: Python 3.11 (o versione più recente)
- [ ] **Codice sorgente**: "Editor incorporato" ("Inline Editor")
- [ ] **Punto di ingresso**: `handle_call`

#### Inserimento Codice
- [ ] **main.py**: Incollare il contenuto del nostro file main.py
- [ ] **requirements.txt**: Incollare `functions-framework==3.*`
- [ ] Cliccare "ESEGUI IL DEPLOYMENT" ("DEPLOY")

### Fase 3: Verifica e Test
- [ ] Attendere il completamento del deploy (1-2 minuti)
- [ ] Eseguire test curl per validare la funzione
- [ ] Verificare la risposta JSON corretta
- [ ] Controllare i log nella console GCP

### Fase 4: Integrazione con Retell
- [ ] Copiare l'URL della funzione
- [ ] Inserire l'URL in Retell AI come endpoint webhook
- [ ] Testare l'integrazione completa

## 🧪 Test di Validazione

### Comando curl per test
```bash
curl -X POST -H "Content-Type: application/json" \
-d '{"transcript": "questo è un test da riga di comando"}' \
[URL_DELLA_FUNZIONE]
```

### Risultato atteso
```json
{
  "response_text": "Ho sentito che hai detto: questo è un test da riga di comando"
}
```

## 📊 Monitoraggio Post-Deploy
- [ ] Verificare le metriche di performance
- [ ] Controllare i log per errori
- [ ] Monitorare l'utilizzo delle risorse
- [ ] Testare la scalabilità

## 🔧 Troubleshooting
- **Errore 403**: Verificare autenticazione disabilitata
- **Errore 500**: Controllare log e sintassi Python
- **Timeout**: Verificare regione e runtime

## 📞 Supporto
- Log disponibili nella console GCP Cloud Functions
- Stack trace dettagliati per errori Python
- Metriche di performance e utilizzo

## 🎯 Obiettivo Finale
Endpoint API pubblico funzionante su GCP che:
- ✅ Accetta richieste POST da Retell AI
- ✅ Processa il testo della trascrizione
- ✅ Restituisce risposta JSON valida
- ✅ È accessibile pubblicamente senza autenticazione
- ✅ È scalabile e monitorabile
