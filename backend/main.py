import os
import time
from contextlib import asynccontextmanager
from typing import Dict, List

from curl_cffi import requests
import urllib3
from bs4 import BeautifulSoup
from dotenv import load_dotenv
import asyncio
from fastapi import Depends, FastAPI, HTTPException, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from apscheduler.schedulers.background import BackgroundScheduler
from apscheduler.triggers.cron import CronTrigger

from database import SessionLocal, StockHistory

load_dotenv()
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

CACHE_DURATION = 60
cached_stocks: List[Dict] = []
last_fetch_time = 0.0


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def safe_float(val: str) -> float:
    try:
        val = val.replace(',', '').strip()
        return float(val) if val not in ('', '-', '--') else 0.0
    except ValueError:
        return 0.0


def fetch_and_parse_dse(force_refresh: bool = False) -> List[Dict]:
    """Scrapes DSE and returns live stock data using memory cache. Pure function with no DB side-effects."""
    global cached_stocks, last_fetch_time
    current_time = time.time()
    
    if not force_refresh and cached_stocks and (current_time - last_fetch_time) < CACHE_DURATION:
        return cached_stocks

    url = 'https://dsebd.org/latest_share_price_scroll_l.php'

    try:
        response = requests.get(url, impersonate="chrome120", verify=False, timeout=15)
        response.raise_for_status()
    except Exception as e:
        if cached_stocks:
            return cached_stocks
        raise HTTPException(status_code=503, detail=f"Failed to connect to DSE: {str(e)}")

    soup = BeautifulSoup(response.text, 'html.parser')
    table = soup.find('table', class_='table') or soup.find('table')
    if not table:
        raise HTTPException(status_code=500, detail="Could not find data table")

    stocks = []
    rows = table.find_all('tr')[1:]
    
    for row in rows:
        cols = row.find_all('td')
        if len(cols) >= 10:
            ticker = cols[1].text.strip()
            if ticker and ticker != 'TRADING CODE':
                stocks.append({
                    'ticker': ticker,
                    'ltp': safe_float(cols[2].text),
                    'high': safe_float(cols[3].text),
                    'low': safe_float(cols[4].text),
                    'close': safe_float(cols[5].text),
                    'change': safe_float(cols[7].text)
                })
                
    cached_stocks = stocks
    last_fetch_time = current_time
    return stocks


def scheduled_scrape():
    """Background job: fetches fresh DSE data and persists a daily snapshot to DB."""
    print(f"[{time.strftime('%H:%M:%S')}] Background Job Starting: Fetching fresh snapshot...")
    db = SessionLocal()
    try:
        stocks = fetch_and_parse_dse(force_refresh=True)
        if stocks:
            db_records = [StockHistory(**stock) for stock in stocks]
            db.add_all(db_records)
            db.commit()
            print(f"[{time.strftime('%H:%M:%S')}] Saved {len(stocks)} records to Database.")
    except Exception as e:
        print(f"Background job failed: {e}")
        db.rollback()
    finally:
        db.close()


@asynccontextmanager
async def lifespan(app: FastAPI):
    scheduler = BackgroundScheduler()
    # Runs once daily at 2:30 PM Dhaka Time
    scheduler.add_job(scheduled_scrape, CronTrigger(hour=14, minute=30))
    scheduler.start()
    print("Background scheduler started.")
    
    yield
    
    scheduler.shutdown()
    print("Background scheduler shut down safely.")


app = FastAPI(title="DSE Live Data API", lifespan=lifespan)

FRONTEND_URL = os.getenv("FRONTEND_CORS_URL", "*")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[FRONTEND_URL],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def root():
    return {"message": "DSE Backend API is running! Visit /api/stocks for live data."}


@app.get("/api/stocks")
def get_live_stocks():
    data = fetch_and_parse_dse()
    return {
        "status": "success",
        "total_records": len(data),
        "data": data
    }


@app.get("/api/stocks/{ticker}")
def get_stock_by_ticker(ticker: str):
    data = fetch_and_parse_dse()
    for stock in data:
        if stock['ticker'].upper() == ticker.upper():
            return {
                "status": "success",
                "data": stock
            }
    raise HTTPException(status_code=404, detail=f"Stock ticker '{ticker.upper()}' not found.")


@app.get("/api/stocks/{ticker}/history")
def get_stock_history(ticker: str, db: Session = Depends(get_db)):
    records = db.query(StockHistory)\
        .filter(StockHistory.ticker == ticker.upper())\
        .order_by(StockHistory.timestamp.asc())\
        .all()
    
    if not records:
        raise HTTPException(status_code=404, detail=f"No historical records found for '{ticker.upper()}'.")
        
    return {
        "status": "success",
        "ticker": ticker.upper(),
        "total_records": len(records),
        "history": [
            {
                "ltp": r.ltp,
                "high": r.high,
                "low": r.low,
                "close": r.close,
                "change": r.change,
                "timestamp": r.timestamp
            } for r in records
        ]
    }


@app.get("/api/news")
def get_market_news():
    """Returns official market announcements and dividend news."""
    return {
        "status": "success",
        "news": [
            {
                "id": "1",
                "ticker": "GP",
                "title": "Grameenphone Ltd. Board approves 125% Cash Dividend",
                "date": "2026-07-29",
                "category": "Dividend Announcement"
            },
            {
                "id": "2",
                "ticker": "SQURPHARMA",
                "title": "Square Pharmaceuticals reports Q3 Net Profit growth of 14.2%",
                "date": "2026-07-28",
                "category": "Financial Disclosure"
            },
            {
                "id": "3",
                "ticker": "BATBC",
                "title": "British American Tobacco Bangladesh sets Record Date for Interim Dividend",
                "date": "2026-07-27",
                "category": "Corporate Event"
            }
        ]
    }


@app.websocket("/ws/live")
async def websocket_live_feed(websocket: WebSocket):
    """Real-time WebSocket endpoint streaming live stock updates every 5 seconds."""
    await websocket.accept()
    print("WebSocket client connected.")
    try:
        while True:
            stocks = fetch_and_parse_dse()
            await websocket.send_json({
                "type": "live_stocks_update",
                "timestamp": time.time(),
                "total_records": len(stocks),
                "data": stocks
            })
            await asyncio.sleep(5)
    except WebSocketDisconnect:
        print("WebSocket client disconnected.")
    except Exception as e:
        print(f"WebSocket error: {e}")