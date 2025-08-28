#!/usr/bin/env python3
"""
Script di test locale per la funzione handle_call
Esegue test locali per verificare la logica prima del deploy su GCP
"""

import json
from unittest.mock import Mock

# Importa la nostra funzione
from main import handle_call

def create_mock_request(method='POST', json_data=None):
    """Crea una richiesta mock per testare la funzione"""
    request = Mock()
    request.method = method
    request.get_json = Mock(return_value=json_data)
    return request

def test_successful_request():
    """Test di una richiesta POST valida"""
    print("🧪 Test 1: Richiesta POST valida")
    
    test_data = {"transcript": "ciao mondo"}
    request = create_mock_request('POST', test_data)
    
    response, status_code = handle_call(request)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 200
    assert "ciao mondo" in response.get_data(as_text=True)
    print("   ✅ Test superato!\n")

def test_invalid_method():
    """Test di una richiesta con metodo non valido"""
    print("🧪 Test 2: Metodo HTTP non valido")
    
    request = create_mock_request('GET', None)
    
    response, status_code = handle_call(request)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 405
    print("   ✅ Test superato!\n")

def test_invalid_json():
    """Test di una richiesta con JSON non valido"""
    print("🧪 Test 3: JSON non valido")
    
    request = create_mock_request('POST', None)
    
    response, status_code = handle_call(request)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 400
    print("   ✅ Test superato!\n")

def test_empty_transcript():
    """Test con transcript vuoto"""
    print("🧪 Test 4: Transcript vuoto")
    
    test_data = {"transcript": ""}
    request = create_mock_request('POST', test_data)
    
    response, status_code = handle_call(request)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 200
    response_text = response.get_data(as_text=True)
    assert "Ho sentito che hai detto:" in response_text
    print("   ✅ Test superato!\n")

def test_missing_transcript():
    """Test con transcript mancante"""
    print("🧪 Test 5: Transcript mancante")
    
    test_data = {}
    request = create_mock_request('POST', test_data)
    
    response, status_code = handle_call(request)
    
    print(f"   Status Code: {status_code}")
    print(f"   Response: {response}")
    
    # Verifica
    assert status_code == 200
    response_text = response.get_data(as_text=True)
    assert "non ho capito bene" in response_text
    print("   ✅ Test superato!\n")

def run_all_tests():
    """Esegue tutti i test"""
    print("🚀 Avvio test locali per la funzione handle_call\n")
    
    try:
        test_successful_request()
        test_invalid_method()
        test_invalid_json()
        test_empty_transcript()
        test_missing_transcript()
        
        print("🎉 Tutti i test sono stati superati con successo!")
        print("✅ La funzione è pronta per il deploy su Google Cloud Functions")
        
    except Exception as e:
        print(f"❌ Test fallito: {e}")
        return False
    
    return True

if __name__ == "__main__":
    run_all_tests()
