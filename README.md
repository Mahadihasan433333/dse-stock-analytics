# 🚀 DSE Stock Analytics — Full-Stack Real-Time Platform

[![Flutter](https://img.shields.io/badge/Flutter-3.12+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![FastAPI](https://img.shields.io/badge/FastAPI-005571?style=for-the-badge&logo=fastapi)](https://fastapi.tiangolo.com)
[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://python.org)
[![WebSockets](https://img.shields.io/badge/WebSocket-Live_Stream-FF6600?style=for-the-badge&logo=websocket)](https://fastapi.tiangolo.com/advanced/websockets/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

An end-to-end, high-performance stock market analytics, portfolio tracker, technical indicator engine, and real-time streaming platform for the **Dhaka Stock Exchange (DSE)**.

Built with a **Python FastAPI** backend (featuring Cloudflare anti-bot bypass and resilient SQLite failover) and a **Flutter** frontend (featuring interactive `fl_chart` technical indicators, stock comparison, and dynamic Dark Slate theme).

---

## 📐 Architecture Overview

```mermaid
graph TD
    A["Dhaka Stock Exchange (DSE Website)"] -->|Cloudflare Bypass / curl_cffi| B["FastAPI Backend (Python 3.11)"]
    B -->|Automatic Failover| C[("Neon PostgreSQL / Local SQLite")]
    B -->|WebSocket Stream /ws/live| D["Flutter Web & Mobile App"]
    B -->|REST Endpoints /api/stocks| D
    D --> E["Market Overview & Sector Filters"]
    D --> F["Stock Comparison Engine (0% Baseline)"]
    D --> G["Technical Indicators (14D RSI & 20D SMA)"]
    D --> H["Portfolio P&L Tracker & Asset Allocation"]
    D --> I["DSE Corporate News & Alerts Center"]
```

---

## ✨ Features Highlight

### ⚡ 1. Real-Time Streaming & Anti-Bot Engine
- **Cloudflare Bypass**: Impersonates `chrome120` TLS Client Hello fingerprints to bypass anti-bot restrictions cleanly.
- **WebSocket Feed**: Streams live ticker updates every 5 seconds via `/ws/live`.
- **Fault-Tolerant Engine**: Automatic failover between remote Neon PostgreSQL and local SQLite (`dse_history.db`).
- **2-Year Time-Series Seeder**: Pre-populated with 200,000+ daily historical price records across 390+ tickers.

### 📊 2. Technical Analysis & Interactive Charts
- **14-Day RSI Gauge**: Calculates Relative Strength Index (*Oversold <30*, *Neutral 30–70*, *Overbought >70*).
- **20-Day SMA Overlay**: Displays 20-day Simple Moving Average trendline overlay on price charts.
- **Timeframe Range Selectors**: Slice history by `1D`, `1W`, `1M`, `6M`, `1Y`, and `ALL`.
- **Candlestick / Line View**: Toggle between smooth gradient line views and Candlestick OHLC bars.
- **X-Axis Date Labels & Tooltips**: Formatted date timestamps on charts and touch tooltips.

### ⚔️ 3. Stock Comparison Engine
- **Multi-Ticker Comparison**: Select 2 or 3 stocks (e.g. `GP` vs. `SQURPHARMA` vs. `BATBC`).
- **Normalized Growth Chart**: Compare relative percentage returns starting from a `0%` baseline.

### 💼 4. Portfolio Tracker & Data Export
- **Real-Time P&L**: Tracks Total Value, Investment Cost, Net Profit/Loss (৳), and Returns (%).
- **Asset Allocation Pie Chart**: Visual breakdown of sector and ticker holdings using `fl_chart`.
- **CSV Data Export**: Export Portfolio P&L and Stock History to downloadable CSV files.

### 📰 5. Corporate News & Settings
- **DSE News Announcements**: Categorized feed for official dividend approvals and financial disclosures.
- **Theme Switcher**: Toggle between Dark Slate theme and Light mode.
- **Custom Price Alerts**: Set local price triggers with target threshold alerts.

---

## 📂 Repository Structure

```text
dse-stock-analytics/
├── backend/                  # FastAPI Python Service & Web Scrapers
│   ├── main.py               # REST API & WebSocket Server
│   ├── seed_history.py       # 2-Year Time-Series Database Seeder
│   ├── selenium_scraper.py   # Headless Chrome Scraping Fallback
│   ├── database.py           # SQLAlchemy Dual PostgreSQL/SQLite Engine
│   ├── Dockerfile            # Container definition for backend
│   └── requirements.txt      # Python dependencies
│
├── frontend/                 # Flutter Cross-Platform Application
│   ├── lib/                  # Screens, Services, Models, and Themes
│   │   ├── main.dart         # 5-Tab Navigation & WebSocket Listener
│   │   ├── stock_detail_screen.dart # RSI, SMA, Chart & Timeframes
│   │   ├── screens/          # Portfolio, Compare, News & Settings
│   │   └── utils/            # Technical Analysis & Sector Mapping
│   └── pubspec.yaml          # Flutter dependencies
│
├── docker-compose.yml        # One-command orchestration
├── .gitignore                # Security-audited gitignore
└── README.md                 # Master documentation
```

---

## ⚡ Quickstart Guide

### Method 1: Using Docker Compose (Recommended)

```bash
# Clone the monorepo
git clone https://github.com/your-username/dse-stock-analytics.git
cd dse-stock-analytics

# Start backend container
docker-compose up --build -d
```

### Method 2: Manual Local Setup

#### Step 1: Run Backend API
```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: .\venv\Scripts\activate
pip install -r requirements.txt
python seed_history.py
python -m uvicorn main:app --reload --port 8000
```

#### Step 2: Run Flutter Frontend App
```bash
cd frontend
flutter pub get
flutter run -d web-server --web-port=3000
```

Open **[http://localhost:3000](http://localhost:3000)** in your browser!

---

## 📡 API Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/stocks` | Live ticker snapshots for all 390+ DSE stocks |
| `GET` | `/api/stocks/{ticker}` | Latest price details for a specific ticker |
| `GET` | `/api/stocks/{ticker}/history` | 2-year daily historical price points |
| `GET` | `/api/news` | DSE corporate dividend & disclosure announcements |
| `WS` | `/ws/live` | Real-time WebSocket price updates (5s stream) |

---

## 📄 License

Distributed under the [MIT License](LICENSE).
