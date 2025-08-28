# Guida Operativa: Deploy del Backend "Eco" su Google Cloud Functions

## Obiettivo
Creare un endpoint API pubblico su GCP che accetti una richiesta da Retell AI, esegua la nostra logica "eco", e restituisca una risposta JSON valida.

## Stack Tecnologico
- **Cloud Provider**: Google Cloud Platform
- **Servizio**: Cloud Functions
- **Linguaggio**: Python
- **Endpoint Pubblico**: HTTP Trigger

## Passaggi Operativi

### Fase 1: Preparazione
1. **Verificare l'accesso GCP**
   - Accedere alla [Google Cloud Console](https://console.cloud.google.com/)
   - Selezionare il progetto corretto
   - Verificare che Cloud Functions API sia abilitata

2. **Preparare i file**
   - `main.py` - Codice della funzione
   - `requirements.txt` - Dipendenze

### Fase 2: Creazione della Cloud Function

#### Step 1: Navigazione
- Nella barra di ricerca in alto, scrivere "Cloud Functions"
- Selezionare il servizio Cloud Functions

#### Step 2: Creazione
- Cliccare sul pulsante "CREA FUNZIONE" ("CREATE FUNCTION")

#### Step 3: Configurazione Base (Scheda 1: Ambiente)
- **Ambiente**: Selezionare "1ª generazione" ("1st gen")
- **Nome funzione**: `ai-receptionist-prototype-echo`
- **Regione**: Scegliere `europe-west1` (Belgio) o altra regione europea

#### Step 4: Configurazione Trigger
- **Tipo di trigger**: HTTP
- **URL**: La console mostrerà l'URL pubblico - **COPIALO SUBITO**
- **Autenticazione**: Selezionare "Consenti chiamate non autenticate" ("Allow unauthenticated invocations")
- Cliccare su "SALVA" e poi "AVANTI"

#### Step 5: Configurazione Codice (Scheda 2: Codice)
- **Runtime**: Python 3.11 (o versione più recente)
- **Codice sorgente**: "Editor incorporato" ("Inline Editor")
- **Punto di ingresso**: `handle_call`

#### Step 6: Inserimento Codice
1. **File main.py**:
   - Cancellare il contenuto di default
   - Incollare il nostro codice Python

2. **File requirements.txt**:
   - Cancellare il contenuto di default
   - Incollare: `functions-framework==3.*`

#### Step 7: Deploy
- Cliccare su "ESEGUI IL DEPLOYMENT" ("DEPLOY")
- Attendere 1-2 minuti per il completamento

### Fase 3: Verifica e Test

#### Test con curl
Eseguire questo comando sostituendo `[URL_DELLA_FUNZIONE]` con l'URL reale:

```bash
curl -X POST -H "Content-Type: application/json" \
-d '{"transcript": "questo è un test da riga di comando"}' \
[URL_DELLA_FUNZIONE]
```

#### Risultato Atteso
```json
{
  "response_text": "Ho sentito che hai detto: questo è un test da riga di comando"
}
```

### Fase 4: Validazione
- ✅ Test curl ha successo
- ✅ Risposta JSON corretta
- ✅ URL accessibile pubblicamente
- ✅ Log visibili nella console GCP

## Checklist di Completamento

- [ ] Cloud Function creata con nome corretto
- [ ] Regione impostata su Europa
- [ ] Trigger HTTP configurato
- [ ] Autenticazione disabilitata
- [ ] Codice Python inserito correttamente
- [ ] Requirements.txt configurato
- [ ] Deploy completato con successo
- [ ] Test curl eseguito e validato
- [ ] URL copiato e salvato per Retell

## Troubleshooting

### Problemi Comuni

1. **Errore 403 Forbidden**
   - Verificare che l'autenticazione sia impostata su "non autenticata"

2. **Errore 500 Internal Server Error**
   - Controllare i log nella console GCP
   - Verificare la sintassi del codice Python

3. **Timeout della richiesta**
   - Verificare che la regione sia corretta
   - Controllare che il runtime Python sia supportato

### Supporto
- Log disponibili nella console GCP Cloud Functions
- Stack trace dettagliati per errori Python
- Metriche di performance e utilizzo

## Prossimi Passi
Una volta completato il deploy:
1. Inserire l'URL in Retell AI come endpoint webhook
2. Testare l'integrazione completa
3. Monitorare le performance e i log
4. Preparare il scaling per la produzione
