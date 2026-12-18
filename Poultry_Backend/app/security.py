
import jwt
from datetime import datetime, timedelta, timezone

from pwdlib import PasswordHash
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Admin, Staff
from config import SECRET_KEY, ALGORITHM, ACCESS_TOKEN_EXPIRE_MINUTES


password_hash = PasswordHash.recommended()
bearer_scheme = HTTPBearer(auto_error=False)


def hash_password(password: str) -> str:
    return password_hash.hash(password)


def verify_password(password: str, hashed_password: str) -> bool:
    return password_hash.verify(password, hashed_password)


def create_access_token(account_id: int, role: str) -> str:
    expires = datetime.now(timezone.utc) + timedelta(
        minutes=ACCESS_TOKEN_EXPIRE_MINUTES
    )

    payload = {
        "sub": str(account_id),
        "role": role,
        "exp": expires
    }

    return jwt.encode(
        payload,
        SECRET_KEY,
        algorithm=ALGORITHM
    )


def get_authenticated_account(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db)
):
    unauthorized = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Invalid or expired authentication token.",
        headers={"WWW-Authenticate": "Bearer"}
    )

    if credentials is None:
        raise unauthorized

    try:
        payload = jwt.decode(
            credentials.credentials,
            SECRET_KEY,
            algorithms=[ALGORITHM]
        )

        account_id = int(payload.get("sub"))
        role = payload.get("role")

    except (jwt.InvalidTokenError, ValueError, TypeError):
        raise unauthorized

    if role == "admin":
        account = db.query(Admin).filter(
            Admin.id == account_id
        ).first()

    elif role == "staff":
        account = db.query(Staff).filter(
            Staff.id == account_id
        ).first()

    else:
        raise unauthorized

    if account is None or not account.is_active:
        raise unauthorized

    return account, role


# Admin at staff ay parehong puwedeng gumamit ng regular farm routes.
def get_current_user(
    account_data=Depends(get_authenticated_account)
):
    account, role = account_data
    return account


# Admin-only operations.
def get_current_admin(
    account_data=Depends(get_authenticated_account)
):
    account, role = account_data

    if role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin access required."
        )

    return account
