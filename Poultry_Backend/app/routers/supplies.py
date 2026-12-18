from app.security import get_current_admin
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import FarmSupply, FeedConsumption
from app.schemas import (
    FarmSupplyCreate,
    FarmSupplyResponse,
    FeedConsumptionCreate,
    FeedConsumptionResponse,
)

router = APIRouter(
    prefix="/supplies",
    tags=["Farm Supplies"]
)


# ==========================================
# 1. FARM SUPPLIES - STATIC ROUTES
# ==========================================

@router.post("/", response_model=FarmSupplyResponse, status_code=201)
def create_supply(
    supply: FarmSupplyCreate,
    db: Session = Depends(get_db)
):
    new_supply = FarmSupply(**supply.model_dump())

    try:
        db.add(new_supply)
        db.commit()
        db.refresh(new_supply)
        return new_supply
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to create farm supply"
        )


@router.get("/", response_model=list[FarmSupplyResponse])
def get_supplies(db: Session = Depends(get_db)):
    """Return active supplies only."""
    return db.query(FarmSupply).filter(
        FarmSupply.is_active.is_(True)
    ).order_by(
        FarmSupply.supply_name.asc()
    ).all()


@router.get("/archived", response_model=list[FarmSupplyResponse])
def get_archived_supplies(db: Session = Depends(get_db)):
    """Return archived supplies."""
    return db.query(FarmSupply).filter(
        FarmSupply.is_active.is_(False)
    ).order_by(
        FarmSupply.supply_name.asc()
    ).all()


# ==========================================
# 2. FEED CONSUMPTION
# Keep these routes BEFORE /{supply_id}
# ==========================================

@router.post(
    "/consumption",
    response_model=FeedConsumptionResponse,
    status_code=201
)
def create_feed_consumption(
    consumption: FeedConsumptionCreate,
    db: Session = Depends(get_db)
):
    supply = db.query(FarmSupply).filter(
        FarmSupply.id == consumption.farm_supply_id
    ).first()

    if not supply:
        raise HTTPException(
            status_code=404,
            detail="Farm supply not found"
        )

    if not supply.is_active:
        raise HTTPException(
            status_code=400,
            detail="This supply is archived and cannot be used for new consumption"
        )

    if supply.quantity_available < consumption.quantity_used:
        raise HTTPException(
            status_code=400,
            detail="Insufficient supply quantity"
        )

    if supply.unit != consumption.unit:
        raise HTTPException(
            status_code=400,
            detail="Consumption unit must match supply unit"
        )

    new_consumption = FeedConsumption(
        **consumption.model_dump()
    )

    try:
        supply.quantity_available -= consumption.quantity_used

        db.add(new_consumption)
        db.commit()
        db.refresh(new_consumption)

        return new_consumption

    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to record feed consumption"
        )


@router.get(
    "/consumption",
    response_model=list[FeedConsumptionResponse]
)
def get_feed_consumption(db: Session = Depends(get_db)):
    return db.query(FeedConsumption).order_by(
        FeedConsumption.consumption_date.desc(),
        FeedConsumption.id.desc()
    ).all()


@router.get(
    "/consumption/{consumption_id}",
    response_model=FeedConsumptionResponse
)
def get_consumption(
    consumption_id: int,
    db: Session = Depends(get_db)
):
    consumption = db.query(FeedConsumption).filter(
        FeedConsumption.id == consumption_id
    ).first()

    if not consumption:
        raise HTTPException(
            status_code=404,
            detail="Feed consumption record not found"
        )

    return consumption


@router.delete("/consumption/{consumption_id}")
def delete_consumption(
    consumption_id: int,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin)
):
    consumption = db.query(FeedConsumption).filter(
        FeedConsumption.id == consumption_id
    ).first()

    if not consumption:
        raise HTTPException(
            status_code=404,
            detail="Feed consumption record not found"
        )

    supply = db.query(FarmSupply).filter(
        FarmSupply.id == consumption.farm_supply_id
    ).first()

    try:
        # Restore the quantity used, even if the supply is archived.
        if supply:
            supply.quantity_available += consumption.quantity_used

        db.delete(consumption)
        db.commit()

        return {
            "message": "Feed consumption deleted successfully"
        }

    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to delete feed consumption"
        )


# ==========================================
# 3. FARM SUPPLIES - ID / ARCHIVE ROUTES
# ==========================================

@router.post("/{supply_id}/restore", response_model=FarmSupplyResponse)
def restore_supply(
    supply_id: int,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin)
):
    supply = db.query(FarmSupply).filter(
        FarmSupply.id == supply_id
    ).first()

    if not supply:
        raise HTTPException(
            status_code=404,
            detail="Supply not found"
        )

    if supply.is_active:
        raise HTTPException(
            status_code=400,
            detail="Supply is already active"
        )

    try:
        supply.is_active = True
        db.commit()
        db.refresh(supply)
        return supply
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to restore farm supply"
        )


@router.get("/{supply_id}", response_model=FarmSupplyResponse)
def get_supply(
    supply_id: int,
    db: Session = Depends(get_db)
):
    supply = db.query(FarmSupply).filter(
        FarmSupply.id == supply_id
    ).first()

    if not supply:
        raise HTTPException(
            status_code=404,
            detail="Supply not found"
        )

    return supply


@router.put("/{supply_id}", response_model=FarmSupplyResponse)
def update_supply(
    supply_id: int,
    updated_supply: FarmSupplyCreate,
    db: Session = Depends(get_db)
):
    supply = db.query(FarmSupply).filter(
        FarmSupply.id == supply_id
    ).first()

    if not supply:
        raise HTTPException(
            status_code=404,
            detail="Supply not found"
        )

    try:
        for key, value in updated_supply.model_dump().items():
            setattr(supply, key, value)

        db.commit()
        db.refresh(supply)

        return supply

    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to update farm supply"
        )


@router.delete("/{supply_id}")
def delete_supply(
    supply_id: int,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin)
):
    """
    Archive the supply instead of permanently deleting it.
    This preserves feed consumption foreign-key history.
    """
    supply = db.query(FarmSupply).filter(
        FarmSupply.id == supply_id
    ).first()

    if not supply:
        raise HTTPException(
            status_code=404,
            detail="Supply not found"
        )

    if not supply.is_active:
        raise HTTPException(
            status_code=400,
            detail="Supply is already archived"
        )

    try:
        supply.is_active = False
        db.commit()
        db.refresh(supply)

        return {
            "message": "Supply archived successfully",
            "supply_id": supply.id,
            "is_active": supply.is_active
        }

    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to archive farm supply"
        )
