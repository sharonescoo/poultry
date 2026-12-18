
from sqlalchemy import (
    Column,
    Integer,
    String,
    Date,
    DateTime,
    ForeignKey,
    Numeric,
    Text,
    Boolean,
    CheckConstraint,
    func
)

from app.database import Base


# ==========================================
# 1. POULTRY INVENTORY
# ==========================================

class PoultryInventory(Base):
    __tablename__ = "poultry_inventory"

    __table_args__ = (
        CheckConstraint(
            "initial_quantity >= 0",
            name="check_initial_quantity"
        ),
        CheckConstraint(
            "current_quantity >= 0",
            name="check_current_quantity"
        ),
    )

    id = Column(Integer, primary_key=True, index=True)

    batch_code = Column(String(50), unique=True, nullable=True)
    breed = Column(String(100), nullable=True)

    initial_quantity = Column(Integer, nullable=False)
    current_quantity = Column(Integer, nullable=False)

    date_received = Column(Date, nullable=False)

    notes = Column(Text, nullable=True)

    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )

    updated_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now()
    )


# ==========================================
# 2. POULTRY LOSSES
# ==========================================

class PoultryLoss(Base):
    __tablename__ = "poultry_losses"

    __table_args__ = (
        CheckConstraint(
            "quantity_lost > 0",
            name="check_quantity_lost"
        ),
    )

    id = Column(Integer, primary_key=True, index=True)

    poultry_inventory_id = Column(
        Integer,
        ForeignKey("poultry_inventory.id"),
        nullable=False
    )

    quantity_lost = Column(Integer, nullable=False)

    loss_date = Column(Date, nullable=False)

    reason = Column(String(255), nullable=True)

    notes = Column(Text, nullable=True)

    recorded_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )


# ==========================================
# 3. EGG PRODUCTION
# ==========================================

class EggProduction(Base):
    __tablename__ = "egg_production"

    __table_args__ = (
        CheckConstraint(
            "trays_collected >= 0",
            name="check_trays_collected"
        ),
        CheckConstraint(
            "loose_eggs >= 0",
            name="check_loose_eggs"
        ),
    )

    id = Column(Integer, primary_key=True, index=True)

    production_date = Column(Date, nullable=False)

    trays_collected = Column(
        Integer,
        nullable=False,
        default=0
    )

    loose_eggs = Column(
        Integer,
        nullable=False,
        default=0
    )

    notes = Column(Text, nullable=True)

    recorded_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )


# ==========================================
# 4. FARM SUPPLIES
# ==========================================

class FarmSupply(Base):
    __tablename__ = "farm_supplies"

    __table_args__ = (
        CheckConstraint(
            "quantity_available >= 0",
            name="check_supply_quantity"
        ),
        CheckConstraint(
            "reorder_level >= 0",
            name="check_reorder_level"
        ),
    )

    id = Column(Integer, primary_key=True, index=True)

    supply_name = Column(String(150), nullable=False)

    category = Column(String(100), nullable=False)

    quantity_available = Column(
        Numeric(12, 2),
        nullable=False,
        default=0
    )

    unit = Column(String(50), nullable=False)

    reorder_level = Column(
        Numeric(12, 2),
        nullable=False,
        default=0
    )

    notes = Column(Text, nullable=True)

    is_active = Column(
        Boolean,
        nullable=False,
        default=True,
        server_default="true"
    )

    last_updated = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now()
    )


# ==========================================
# 5. FEED CONSUMPTION
# ==========================================

class FeedConsumption(Base):
    __tablename__ = "feed_consumption"

    __table_args__ = (
        CheckConstraint(
            "quantity_used > 0",
            name="check_quantity_used"
        ),
    )

    id = Column(Integer, primary_key=True, index=True)

    farm_supply_id = Column(
        Integer,
        ForeignKey("farm_supplies.id"),
        nullable=False
    )

    quantity_used = Column(
        Numeric(12, 2),
        nullable=False
    )

    unit = Column(String(50), nullable=False)

    consumption_date = Column(Date, nullable=False)

    notes = Column(Text, nullable=True)

    recorded_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )


# ==========================================
# 6. TRANSACTIONS
# ==========================================

class Transaction(Base):
    __tablename__ = "transactions"

    __table_args__ = (
        CheckConstraint(
            "amount >= 0",
            name="check_transaction_amount"
        ),
        CheckConstraint(
            "transaction_type IN ('income', 'expense')",
            name="check_transaction_type"
        ),
    )

    id = Column(Integer, primary_key=True, index=True)

    transaction_type = Column(
        String(20),
        nullable=False
    )

    category = Column(String(100), nullable=False)

    description = Column(Text, nullable=True)

    amount = Column(
        Numeric(12, 2),
        nullable=False
    )

    transaction_date = Column(Date, nullable=False)

    payment_method = Column(String(50), nullable=True)

    notes = Column(Text, nullable=True)

    recorded_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )


# ==========================================
# 7. ADMIN ACCOUNT
# ==========================================

class Admin(Base):
    __tablename__ = "admins"

    id = Column(Integer, primary_key=True, index=True)

    email = Column(
        String(150),
        unique=True,
        nullable=False,
        index=True
    )

    password_hash = Column(
        String(255),
        nullable=False
    )

    is_active = Column(
        Boolean,
        nullable=False,
        default=True,
        server_default="true"
    )

    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )

    # ==========================================
# 8. STAFF ACCOUNT
# ==========================================

class Staff(Base):
    __tablename__ = "staff"

    id = Column(Integer, primary_key=True, index=True)

    email = Column(
        String(150),
        unique=True,
        nullable=False,
        index=True
    )

    password_hash = Column(
        String(255),
        nullable=False
    )

    is_active = Column(
        Boolean,
        nullable=False,
        default=True,
        server_default="true"
    )

    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )