from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import os

app = FastAPI()

# Get allowed origins from environment variable
allowed_origins = os.getenv("ALLOW_ORIGINS", "http://localhost:5173").split(",")

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=[origin.strip() for origin in allowed_origins],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class NameRequest(BaseModel):
    name: str

@app.get("/")
def read_root():
    return {"message": "Welcome to the API"}

@app.post("/api/greet")
def greet_user(request: NameRequest):
    return {"message": f"Welcome, {request.name}"}
