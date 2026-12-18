from app.security import get_current_admin
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import PoultryInventory, PoultryLoss
from app.schemas import (
    PoultryInventoryCreate,
    PoultryInventoryResponse,
    PoultryLossCreate,
    PoultryLossResponse
)

router = APIRouter(
    prefix="/poultry",
    tags=["Poultry Inventory"]
)


# 1. Add a new poultry batch
@router.post(
    "/",
    response_model=PoultryInventoryResponse,
    status_code=status.HTTP_201_CREATED
)
def create_poultry(
    poultry: PoultryInventoryCreate,
    db: Session = Depends(get_db)
):
    if poultry.current_quantity > poultry.initial_quantity:
        raise HTTPException(
            status_code=400,
            detail="Current quantity cannot exceed initial quantity."
        )

    existing_batch = db.query(PoultryInventory).filter(
        PoultryInventory.batch_code == poultry.batch_code
    ).first()

    if existing_batch:
        raise HTTPException(
            status_code=400,
            detail="Batch code already exists."
        )

    new_poultry = PoultryInventory(**poultry.model_dump())

    db.add(new_poultry)
    db.commit()
    db.refresh(new_poultry)

    return new_poultry


# 2. View all poultry batches
@router.get("/", response_model=list[PoultryInventoryResponse])
def get_all_poultry(db: Session = Depends(get_db)):
    return db.query(PoultryInventory).order_by(
        PoultryInventory.id.desc()
    ).all()

# 2.1 View all poultry losses
@router.get(
    "/losses",
    response_model=list[PoultryLossResponse]
)
def get_all_poultry_losses(db: Session = Depends(get_db)):
    return db.query(PoultryLoss).order_by(
        PoultryLoss.id.desc()
    ).all()


# 3. View a specific poultry batch
@router.get("/{poultry_id}", response_model=PoultryInventoryResponse)
def get_poultry(
    poultry_id: int,
    db: Session = Depends(get_db)
):
    poultry = db.query(PoultryInventory).filter(
        PoultryInventory.id == poultry_id
    ).first()

    if not poultry:
        raise HTTPException(
            status_code=404,
            detail="Poultry batch not found."
        )

    return poultry


# 4. Update poultry batch information
@router.put("/{poultry_id}", response_model=PoultryInventoryResponse)
def update_poultry(
    poultry_id: int,
    poultry_data: PoultryInventoryCreate,
    db: Session = Depends(get_db)
):
    poultry = db.query(PoultryInventory).filter(
        PoultryInventory.id == poultry_id
    ).first()

    if not poultry:
        raise HTTPException(
            status_code=404,
            detail="Poultry batch not found."
        )

    if poultry_data.current_quantity > poultry_data.initial_quantity:
        raise HTTPException(
            status_code=400,
            detail="Current quantity cannot exceed initial quantity."
        )

    duplicate_batch = db.query(PoultryInventory).filter(
        PoultryInventory.batch_code == poultry_data.batch_code,
        PoultryInventory.id != poultry_id
    ).first()

    if duplicate_batch:
        raise HTTPException(
            status_code=400,
            detail="Batch code already exists."
        )

    for key, value in poultry_data.model_dump().items():
        setattr(poultry, key, value)

    db.commit()
    db.refresh(poultry)

    return poultry


# 5. Delete a poultry batch
def delete_poultry(
    poultry_id: int,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin)
):
    poultry = db.query(PoultryInventory).filter(
        PoultryInventory.id == poultry_id
    ).first()

    if not poultry:
        raise HTTPException(
            status_code=404,
            detail="Poultry batch not found."
        )

    existing_losses = db.query(PoultryLoss).filter(
        PoultryLoss.poultry_inventory_id == poultry_id
    ).first()

    if existing_losses:
        raise HTTPException(
            status_code=400,
            detail="Cannot delete this batch because it has recorded poultry losses."
        )

    db.delete(poultry)
    db.commit()

    return {"message": "Poultry batch deleted successfully."}


# 6. Record poultry losses and automatically update inventory
@router.post(
    "/losses",
    response_model=PoultryLossResponse,
    status_code=status.HTTP_201_CREATED
)
def create_poultry_loss(
    loss: PoultryLossCreate,
    db: Session = Depends(get_db)
):
    poultry = db.query(PoultryInventory).filter(
        PoultryInventory.id == loss.poultry_inventory_id
    ).with_for_update().first()

    if not poultry:
        raise HTTPException(
            status_code=404,
            detail="Poultry batch not found."
        )

    if loss.quantity_lost > poultry.current_quantity:
        raise HTTPException(
            status_code=400,
            detail="Loss quantity cannot exceed the current poultry quantity."
        )

    new_loss = PoultryLoss(**loss.model_dump())

    try:
        poultry.current_quantity -= loss.quantity_lost

        db.add(new_loss)
        db.commit()
        db.refresh(new_loss)

        return new_loss

    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to record poultry loss."
        )
