import functions_framework
from flask import jsonify

# Questo decorator registra la funzione per essere attivata da richieste HTTP
@functions_framework.http
def handle_call(request):
    """
    Gestisce le richieste HTTP in arrivo da Retell AI.
    """
    try:
        # 1. Verifica che la richiesta sia di tipo POST
        if request.method != 'POST':
            return 'Metodo non consentito', 405

        # 2. Estrai i dati JSON dal corpo della richiesta
        request_json = request.get_json(silent=True)
        if request_json is None:
            return 'Richiesta JSON non valida', 400

        # 3. Estrai il testo della trascrizione
        transcribed_text = request_json.get('transcript', 'non ho capito bene')
        
        # Stampa il testo nei log per il debug
        print(f"Testo ricevuto da Retell: {transcribed_text}")

        # 4. Crea la risposta "eco"
        response_text = f"Ho sentito che hai detto: {transcribed_text}"

        # 5. Costruisci il corpo della risposta JSON per Retell
        response_data = {
            "response_text": response_text
        }
        
        # 6. Restituisci la risposta usando jsonify per l'header corretto
        return jsonify(response_data), 200

    except Exception as e:
        # Gestione di eventuali errori
        print(f"Errore: {e}")
        return jsonify({'error': 'Errore interno del server'}), 500
