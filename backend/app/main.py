from fastapi import FastAPI

app = FastAPI(title="TinyKite API", version="0.1.0")


@app.get("/")
def read_root() -> dict:
    return {"message": "Hello from FastAPI"}


@app.get("/health")
def health_check() -> dict:
    return {"status": "ok"}
