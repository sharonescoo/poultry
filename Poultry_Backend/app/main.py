
from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware

from app.routers import (
    poultry,
    production,
    supplies,
    transactions,
    reports,
    auth
)

from app.security import get_authenticated_account


app = FastAPI(
    title="Small-Scale Poultry Farm Inventory and Production Monitoring System",
    description="A web-based system for monitoring poultry inventory, egg production, farm supplies, and transactions.",
    version="1.0.0"
)


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# PUBLIC AUTHENTICATION ROUTES
app.include_router(auth.router)


# PROTECTED FARM ROUTES
# Both ADMIN and STAFF can access these routes after login.

app.include_router(
    poultry.router,
    dependencies=[Depends(get_authenticated_account)]
)

app.include_router(
    production.router,
    dependencies=[Depends(get_authenticated_account)]
)

app.include_router(
    supplies.router,
    dependencies=[Depends(get_authenticated_account)]
)

app.include_router(
    transactions.router,
    dependencies=[Depends(get_authenticated_account)]
)

app.include_router(
    reports.router,
    dependencies=[Depends(get_authenticated_account)]
)


@app.get("/")
def root():
    return {
        "message": "Poultry Farm Monitoring System API is running!"
    }


@app.get("/health")
def health_check():
    return {"status": "online"}
