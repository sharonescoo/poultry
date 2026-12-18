
import ssl

from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker, declarative_base

from config import DATABASE_URL

# Create secure SSL context
ssl_context = ssl.create_default_context(
    cafile=r"C:\Users\admin\Downloads\prod-ca-2021 (1).crt"
)

# Create database engine
engine = create_engine(
    DATABASE_URL,
    pool_pre_ping=True,
    connect_args={
        "ssl_context": ssl_context
    }
)

# Create database session
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine
)

# Base class for database models
Base = declarative_base()


# Database dependency
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# Test database connection
def test_connection():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        print("Database connection successful!")
        return True

    except Exception as error:
        print("Database connection failed!")
        print(f"Error: {error}")
        return False
