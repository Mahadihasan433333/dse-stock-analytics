import os
from datetime import datetime, timezone
from dotenv import load_dotenv
from sqlalchemy import Column, DateTime, Float, Index, Integer, String, create_engine
from sqlalchemy.orm import declarative_base, sessionmaker

load_dotenv()

# Get the URL from the .env file
raw_url = os.getenv("DATABASE_URL")

# Check if PostgreSQL URL is provided, otherwise fallback to local SQLite
if raw_url and not raw_url.startswith("sqlite"):
    if raw_url.startswith("postgres://"):
        raw_url = raw_url.replace("postgres://", "postgresql://", 1)
    SQLALCHEMY_DATABASE_URL = raw_url
else:
    SQLALCHEMY_DATABASE_URL = "sqlite:///./dse_history.db"

# Conditional connect_args: check_same_thread is strictly for SQLite
connect_args = {"check_same_thread": False} if "sqlite" in SQLALCHEMY_DATABASE_URL else {}

try:
    engine = create_engine(SQLALCHEMY_DATABASE_URL, connect_args=connect_args)
    # Test connection
    with engine.connect() as conn:
        pass
except Exception as err:
    print(f"[DATABASE NOTICE] Remote database unreachable ({err}). Falling back to local SQLite: sqlite:///./dse_history.db")
    SQLALCHEMY_DATABASE_URL = "sqlite:///./dse_history.db"
    engine = create_engine(SQLALCHEMY_DATABASE_URL, connect_args={"check_same_thread": False})

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

# ... (keep the StockHistory class down here exactly as it is)

class StockHistory(Base):
    __tablename__ = "stock_history"

    id = Column(Integer, primary_key=True, index=True)
    ticker = Column(String, index=True)
    ltp = Column(Float)
    high = Column(Float)
    low = Column(Float)
    close = Column(Float)
    change = Column(Float)
    
    # Modern timezone-aware UTC timestamp
    timestamp = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc))

    # Composite index for fast historical query performance
    __table_args__ = (
        Index("idx_ticker_timestamp", "ticker", "timestamp"),
    )


Base.metadata.create_all(bind=engine)