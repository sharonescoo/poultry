
from datetime import date, datetime
from decimal import Decimal
from typing import Optional

from pydantic import BaseModel, ConfigDict, Field


class PoultryInventoryBase(BaseModel):
    batch_code: str = Field(min_length=1, max_length=50)
    breed: Optional[str] = None
    initial_quantity: int = Field(ge=0)
    current_quantity: int = Field(ge=0)
    date_received: date
    notes: Optional[str] = None


class PoultryInventoryCreate(PoultryInventoryBase):
    pass


class PoultryInventoryResponse(PoultryInventoryBase):
    id: int
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)



class PoultryLossBase(BaseModel):
    poultry_inventory_id: int
    quantity_lost: int = Field(gt=0)
    loss_date: date
    reason: Optional[str] = None
    notes: Optional[str] = None


class PoultryLossCreate(PoultryLossBase):
    pass


class PoultryLossResponse(PoultryLossBase):
    id: int
    recorded_at: datetime

    model_config = ConfigDict(from_attributes=True)



class EggProductionBase(BaseModel):
    production_date: date
    trays_collected: int = Field(ge=0)
    loose_eggs: int = Field(ge=0)
    notes: Optional[str] = None


class EggProductionCreate(EggProductionBase):
    pass


class EggProductionResponse(EggProductionBase):
    id: int
    recorded_at: datetime

    model_config = ConfigDict(from_attributes=True)



class FarmSupplyBase(BaseModel):
    supply_name: str = Field(min_length=1, max_length=150)
    category: str = Field(min_length=1, max_length=100)
    quantity_available: Decimal = Field(ge=0)
    unit: str = Field(min_length=1, max_length=50)
    reorder_level: Decimal = Field(ge=0)
    notes: Optional[str] = None


class FarmSupplyCreate(FarmSupplyBase):
    pass


class FarmSupplyResponse(FarmSupplyBase):
    id: int
    last_updated: datetime

    model_config = ConfigDict(from_attributes=True)



class FeedConsumptionBase(BaseModel):
    farm_supply_id: int
    quantity_used: Decimal = Field(gt=0)
    unit: str = Field(min_length=1, max_length=50)
    consumption_date: date
    notes: Optional[str] = None


class FeedConsumptionCreate(FeedConsumptionBase):
    pass


class FeedConsumptionResponse(FeedConsumptionBase):
    id: int
    recorded_at: datetime

    model_config = ConfigDict(from_attributes=True)



class TransactionBase(BaseModel):
    transaction_type: str = Field(pattern="^(income|expense)$")
    category: str = Field(min_length=1, max_length=100)
    description: Optional[str] = None
    amount: Decimal = Field(ge=0)
    transaction_date: date
    payment_method: Optional[str] = None
    notes: Optional[str] = None


class TransactionCreate(TransactionBase):
    pass


class TransactionResponse(TransactionBase):
    id: int
    recorded_at: datetime

    model_config = ConfigDict(from_attributes=True)
