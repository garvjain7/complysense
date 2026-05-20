import os
import httpx

OLLAMA_HOST = os.getenv("OLLAMA_HOST", "http://localhost:11434")

def check_ollama_connectivity() -> bool:
    """
    Validates that the local Ollama instance is active and accessible.
    """
    try:
        response = httpx.get(OLLAMA_HOST, timeout=2.0)
        # Ollama returns a standard string 'Ollama is running' on the root endpoint with 200 OK
        if response.status_code == 200:
            print(f"Successfully verified connection to Ollama at {OLLAMA_HOST}")
            return True
    except Exception as e:
        print(f"Critical connection check failed for Ollama at {OLLAMA_HOST}. Error details: {e}")
    return False
