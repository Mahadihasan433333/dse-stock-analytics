# 🚀 DSE Stock Analytics - Backend API

[![Python 3.11+](https://img.shields.io/badge/Python-3.11+-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://python.org)
[![FastAPI](https://img.shields.io/badge/FastAPI-005571?style=for-the-badge&logo=fastapi)](https://fastapi.tiangolo.com)
[![WebSockets](https://img.shields.io/badge/WebSocket-Live_Stream-FF6600?style=for-the-badge&logo=websocket)](https://fastapi.tiangolo.com/advanced/websockets/)
[![SQLite](https://img.shields.io/badge/SQLite-Resilient_Failover-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://sqlite.org)

High-performance, fault-tolerant Python FastAPI backend for real-time Dhaka Stock Exchange (DSE) price streaming, time-series data aggregation, market announcements, and automated anti-bot web scraping.

---

## ✨ Features

- **Cloudflare Anti-Bot Bypass**: Uses `curl_cffi` to impersonate `chrome120` TLS Client Hello fingerprints to reliably bypass Cloudflare security rules on DSE endpoints.
- **Headless Chrome Fallback**: Integrates `selenium_scraper.py` with `--headless=new` and local loopback binding to handle complex JavaScript renderings.
- **Fault-Tolerant Database Engine**: Dual strategy featuring remote Neon PostgreSQL with automatic local SQLite (`dse_history.db`) failover.
- **2-Year Time-Series Database Seeder**: Includes `seed_history.py` to populate 200,000+ daily historical price records across 390+ tickers.
- **Real-Time WebSocket Feed (`/ws/live`)**: Streams live ticker updates every 5 seconds to connected clients.
- **REST Endpoints**: Serves live ticker snapshots, 2-year history logs, and official corporate dividend announcements.

---

## 🛠️ Tech Stack

- **Framework**: FastAPI (Python 3.11+)
- **Scraping Engine**: `curl_cffi`, BeautifulSoup4, Selenium Chrome WebDriver
- **Database / ORM**: SQLAlchemy, SQLite 3, PostgreSQL (`psycopg2`)
- **WebSockets & Async**: `asyncio`, `web_socket_channel`
- **Scheduler**: APScheduler for automated market polling

---

## 🚀 Quickstart Guide

### 1. Local Setup

```bash
# Clone the repository
git clone https://github.com/your-username/dse-app-backend.git
cd dse-app-backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: .\venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Copy environment variables template
cp .env.example .env

# Seed 2-year historical database
python seed_history.py

# Start FastAPI server
python -m uvicorn main:app --reload --port 8000
```

### 2. Docker Setup

```bash
docker-compose up --build -d
```

Access API Documentation at: **[http://localhost:8000/docs](http://localhost:8000/docs)**

---

## 📡 API Reference

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/stocks` | Returns real-time market snapshot for all 390+ DSE stocks |
| `GET` | `/api/stocks/{ticker}` | Returns current price details for a specific stock ticker |
| `GET` | `/api/stocks/{ticker}/history` | Returns 2-year historical daily price points for charting |
| `GET` | `/api/news` | Returns official corporate dividend and disclosure announcements |
| `WS` | `/ws/live` | WebSocket connection streaming real-time stock updates every 5s |

---

## 📄 License

Distributed under the [MIT License](LICENSE).
