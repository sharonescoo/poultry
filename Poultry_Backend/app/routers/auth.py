
from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, EmailStr, Field
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Admin, Staff
from app.security import (
    hash_password,
    verify_password,
    create_access_token,
    get_authenticated_account
)
from config import ACCESS_TOKEN_EXPIRE_MINUTES


router = APIRouter(
    prefix="/auth",
    tags=["Authentication"]
)


class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str
    expires_in: int
    role: str


@router.post("/register", status_code=status.HTTP_201_CREATED)
def register(
    credentials: RegisterRequest,
    db: Session = Depends(get_db)
):
    email = str(credentials.email).strip().lower()

    existing_admin = db.query(Admin).filter(
        Admin.email == email
    ).first()

    existing_staff = db.query(Staff).filter(
        Staff.email == email
    ).first()

    if existing_admin or existing_staff:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email is already registered."
        )

    new_staff = Staff(
        email=email,
        password_hash=hash_password(credentials.password),
        is_active=True
    )

    db.add(new_staff)
    db.commit()
    db.refresh(new_staff)

    return {
        "message": "Staff account created successfully.",
        "id": new_staff.id,
        "email": new_staff.email,
        "role": "staff",
        "is_active": new_staff.is_active
    }


@router.post("/login", response_model=TokenResponse)
def login(
    credentials: LoginRequest,
    db: Session = Depends(get_db)
):
    email = str(credentials.email).strip().lower()

    account = db.query(Admin).filter(
        Admin.email == email
    ).first()

    role = "admin"

    if account is None:
        account = db.query(Staff).filter(
            Staff.email == email
        ).first()
        role = "staff"

    if account is None or not account.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password."
        )

    if not verify_password(
        credentials.password,
        account.password_hash
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password."
        )

    token = create_access_token(account.id, role)

    return {
        "access_token": token,
        "token_type": "bearer",
        "expires_in": ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        "role": role
    }


@router.get("/me")
def get_current_profile(
    account_data=Depends(get_authenticated_account)
):
    account, role = account_data

    return {
        "id": account.id,
        "email": account.email,
        "role": role,
        "is_active": account.is_active
    }
