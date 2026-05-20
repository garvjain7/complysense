from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.services.ollama_service import check_ollama_connectivity, OLLAMA_HOST

app = FastAPI(
    title="ComplySense AI Service",
    description="Python FastAPI backend executing RAG pipelines and offline local LLM operations via Ollama.",
    version="0.1.0"
)

# CORS configurations
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.on_event("startup")
def startup_event():
    print("Initiating ComplySense AI service startup checks...")
    # Strict Ollama presence verification (Constraint A3)
    if not check_ollama_connectivity():
        raise RuntimeError(
            f"CRITICAL ERROR: Unable to establish connection to the Ollama host at '{OLLAMA_HOST}'. "
            "complysense-ai cannot initialize without an active local LLM model host. "
            "Please ensure Ollama is launched, running, and listening on the specified host."
        )
    print("Startup checks successful. AI Service is fully operational.")

@app.get("/health")
def health_check():
    """
    Health check route used by Express backend to detect AI operational state.
    """
    return {"status": "OK", "model_host": OLLAMA_HOST}
