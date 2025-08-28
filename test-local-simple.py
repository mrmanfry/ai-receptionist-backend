#!/usr/bin/env python3
"""
Script di test semplificato per la logica della funzione
Testa la logica core senza dipendenze esterne
"""

import json

def handle_call_logic(request_method, request_json):
    """
    Versione semplificata della logica della funzione per test locali
    """
    try:
        # 1. Verifica che la richiesta sia di tipo POST
        if request_method != 'POST':
            return 'Metodo non consentito', 405

        # 2. Estrai i dati JSON dal corpo della richiesta
        if request_json is None:
            return 'Richiesta JSON non valida', 400

        # 3. Estrai il testo della trascrizione
        transcribed_text = request_json.get('transcript', 'non ho capito bene')
        
        # Stampa il testo nei log per il debug
        print(f"Testo ricevuto: {transcribed_text}")

        # 4. Crea la risposta "eco"
        response_text = f"Ho sentito che hai detto: {transcribed_text}"

        # 5. Costruisci il corpo della risposta JSON per Retell
        response_data = {
            "response_text": response_text
        }
        
        # 6. Restituisci la risposta
        return response_data, 200

    except Exception as e:
        # Gestione di eventuali errori
        print(f"Errore: {e}")
        return {'error': 'Errore interno del server'}, 500

def test_successful_request():
    """Test di una richiesta POST valida"""
    print("🧪 Test 1: Richiesta POST valida")
    
    test_data = {"transcript": "ciao mondo"}
    response, status_code = handle_call_logic('POST', test_data)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 200
    assert "ciao mondo" in response["response_text"]
    print("   ✅ Test superato!\n")

def test_invalid_method():
    """Test di una richiesta con metodo non valido"""
    print("🧪 Test 2: Metodo HTTP non valido")
    
    response, status_code = handle_call_logic('GET', None)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 405
    print("   ✅ Test superato!\n")

def test_invalid_json():
    """Test di una richiesta con JSON non valido"""
    print("🧪 Test 3: JSON non valido")
    
    response, status_code = handle_call_logic('POST', None)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {status_code}")
    
    # Verifica
    assert status_code == 400
    print("   ✅ Test superato!\n")

def test_empty_transcript():
    """Test con transcript vuoto"""
    print("🧪 Test 4: Transcript vuoto")
    
    test_data = {"transcript": ""}
    response, status_code = handle_call_logic('POST', test_data)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 200
    assert "Ho sentito che hai detto:" in response["response_text"]
    print("   ✅ Test superato!\n")

def test_missing_transcript():
    """Test con transcript mancante (dovrebbe usare valore di default)"""
    print("🧪 Test 5: Transcript mancante")
    
    test_data = {}
    response, status_code = handle_call_logic('POST', test_data)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica - dovrebbe usare il valore di default
    assert status_code == 200
    assert "non ho capito bene" in response["response_text"]
    print("   ✅ Test superato!\n")

def test_special_characters():
    """Test con caratteri speciali"""
    print("🧪 Test 6: Caratteri speciali")
    
    test_data = {"transcript": "Ciao! Come stai? È tutto ok?"}
    response, status_code = handle_call_logic('POST', test_data)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 200
    assert "Ciao! Come stai? È tutto ok?" in response["response_text"]
    print("   ✅ Test superato!\n")

def run_all_tests():
    """Esegue tutti i test"""
    print("🚀 Avvio test locali per la logica della funzione\n")
    
    try:
        test_successful_request()
        test_invalid_method()
        test_invalid_json()
        test_empty_transcript()
        test_missing_transcript()
        test_special_characters()
        
        print("🎉 Tutti i test sono stati superati con successo!")
        print("✅ La logica della funzione è corretta e pronta per il deploy")
        print("\n📋 Prossimi passi:")
        print("   1. Deploy su Google Cloud Functions")
        print("   2. Test dell'endpoint live")
        print("   3. Integrazione con Retell AI")
        
    except Exception as e:
        print(f"❌ Test fallito: {e}")
        return False
    
    return True

if __name__ == "__main__":
    run_all_tests()
