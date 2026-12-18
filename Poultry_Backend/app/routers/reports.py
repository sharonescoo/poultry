
from decimal import Decimal
from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func

from app.database import get_db
from app.models import (
    PoultryInventory,
    EggProduction,
    FarmSupply,
    Transaction
)

router = APIRouter(
    prefix="/reports",
    tags=["Farm Reports"]
)


# 1. Overall farm summary
@router.get("/summary")
def get_farm_summary(db: Session = Depends(get_db)):
    total_batches = db.query(func.count(PoultryInventory.id)).scalar() or 0

    total_chickens = db.query(
        func.coalesce(func.sum(PoultryInventory.current_quantity), 0)
    ).scalar()

    total_trays = db.query(
        func.coalesce(func.sum(EggProduction.trays_collected), 0)
    ).scalar()

    total_loose_eggs = db.query(
        func.coalesce(func.sum(EggProduction.loose_eggs), 0)
    ).scalar()

    total_supplies = db.query(func.count(FarmSupply.id)).scalar() or 0

    low_stock_count = db.query(func.count(FarmSupply.id)).filter(
        FarmSupply.quantity_available <= FarmSupply.reorder_level
    ).scalar() or 0

    return {
        "total_poultry_batches": total_batches,
        "total_chickens": total_chickens,
        "total_trays_collected": total_trays,
        "total_loose_eggs": total_loose_eggs,
        "total_supply_items": total_supplies,
        "low_stock_items": low_stock_count
    }



# 2. Egg production report with date filtering
@router.get("/production")
def get_production_report(
    start_date: date = None,
    end_date: date = None,
    db: Session = Depends(get_db)
):
    query = db.query(
        func.count(EggProduction.id).label("total_records"),
        func.coalesce(
            func.sum(EggProduction.trays_collected), 0
        ).label("total_trays"),
        func.coalesce(
            func.sum(EggProduction.loose_eggs), 0
        ).label("total_loose_eggs")
    )

    if start_date:
        query = query.filter(
            EggProduction.production_date >= start_date
        )

    if end_date:
        query = query.filter(
            EggProduction.production_date <= end_date
        )

    records = query.first()

    return {
        "total_production_records": records.total_records,
        "total_trays_collected": records.total_trays,
        "total_loose_eggs": records.total_loose_eggs
    }



# 3. Farm supply report
@router.get("/supplies")
def get_supply_report(db: Session = Depends(get_db)):
    supplies = db.query(FarmSupply).order_by(
        FarmSupply.supply_name.asc()
    ).all()

    low_stock = [
        {
            "id": supply.id,
            "supply_name": supply.supply_name,
            "quantity_available": supply.quantity_available,
            "reorder_level": supply.reorder_level,
            "unit": supply.unit
        }
        for supply in supplies
        if supply.quantity_available <= supply.reorder_level
    ]

    return {
        "total_supply_items": len(supplies),
        "low_stock_count": len(low_stock),
        "low_stock_items": low_stock
    }


# 4. Financial report
@router.get("/financial")
def get_financial_report(db: Session = Depends(get_db)):
    total_income = db.query(
        func.coalesce(func.sum(Transaction.amount), 0)
    ).filter(
        Transaction.transaction_type == "income"
    ).scalar()

    total_expenses = db.query(
        func.coalesce(func.sum(Transaction.amount), 0)
    ).filter(
        Transaction.transaction_type == "expense"
    ).scalar()

    balance = Decimal(str(total_income)) - Decimal(str(total_expenses))

    return {
        "total_income": total_income,
        "total_expenses": total_expenses,
        "remaining_balance": balance
    }
