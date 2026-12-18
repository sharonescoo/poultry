
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import EggProduction
from app.schemas import (
    EggProductionCreate,
    EggProductionResponse
)
from app.security import get_current_admin


router = APIRouter(
    prefix="/production",
    tags=["Egg Production"]
)


# 1. Record daily egg production
@router.post(
    "/",
    response_model=EggProductionResponse,
    status_code=status.HTTP_201_CREATED
)
def create_production(
    production: EggProductionCreate,
    db: Session = Depends(get_db)
):
    new_production = EggProduction(**production.model_dump())

    db.add(new_production)
    db.commit()
    db.refresh(new_production)

    return new_production


# 2. View all egg production records
@router.get("/", response_model=list[EggProductionResponse])
def get_all_production(db: Session = Depends(get_db)):
    return db.query(EggProduction).order_by(
        EggProduction.production_date.desc()
    ).all()


# 3. View a specific production record
@router.get(
    "/{production_id}",
    response_model=EggProductionResponse
)
def get_production(
    production_id: int,
    db: Session = Depends(get_db)
):
    production = db.query(EggProduction).filter(
        EggProduction.id == production_id
    ).first()

    if not production:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Production record not found."
        )

    return production


# 4. Update an egg production record
@router.put(
    "/{production_id}",
    response_model=EggProductionResponse
)
def update_production(
    production_id: int,
    production_data: EggProductionCreate,
    db: Session = Depends(get_db)
):
    production = db.query(EggProduction).filter(
        EggProduction.id == production_id
    ).first()

    if not production:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Production record not found."
        )

    for key, value in production_data.model_dump().items():
        setattr(production, key, value)

    db.commit()
    db.refresh(production)

    return production


# 5. Delete an egg production record (Admin only)
@router.delete("/{production_id}")
def delete_production(
    production_id: int,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin)
):
    production = db.query(EggProduction).filter(
        EggProduction.id == production_id
    ).first()

    if not production:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Production record not found."
        )

    db.delete(production)
    db.commit()

    return {
        "message": "Egg production record deleted successfully."
    }
