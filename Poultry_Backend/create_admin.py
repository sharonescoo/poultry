
from getpass import getpass

from app.database import engine, SessionLocal
from app.models import Admin
from app.security import hash_password


def create_admin():
    print("=== CREATE ADMIN ACCOUNT ===")

    email = input("Admin email: ").strip().lower()

    if not email:
        print("Email is required.")
        return

    password = getpass("Admin password: ")
    confirm_password = getpass("Confirm password: ")

    if len(password) < 8:
        print("Password must be at least 8 characters.")
        return

    if password != confirm_password:
        print("Passwords do not match.")
        return

    Admin.__table__.create(bind=engine, checkfirst=True)

    db = SessionLocal()

    try:
        existing_admin = db.query(Admin).filter(
            Admin.email == email
        ).first()

        if existing_admin:
            print("An admin with this email already exists.")
            return

        admin = Admin(
            email=email,
            password_hash=hash_password(password),
            is_active=True
        )

        db.add(admin)
        db.commit()

        print("Admin account created successfully!")

    except Exception:
        db.rollback()
        raise

    finally:
        db.close()


if __name__ == "__main__":
    create_admin()
