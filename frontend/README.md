# 📊 DSE Stock Analytics - Flutter App

[![Flutter](https://img.shields.io/badge/Flutter-3.12+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Material 3](https://img.shields.io/badge/Material_3-Dark_Slate_Theme-7B1FA2?style=for-the-badge&logo=materialdesign)](https://m3.material.io)

Modern, real-time Dhaka Stock Exchange (DSE) stock analytics, portfolio P&L tracker, stock comparison engine, technical indicator suite (RSI & SMA), and news feed application built in Flutter for Web, Mobile, and Desktop.

---

## ✨ Features Showcase

### 1. ⚡ Live Market Feed & Real-Time WebSockets
- **Live Streaming**: Subscribes to `ws://127.0.0.1:8000/ws/live` to update market prices every 5 seconds.
- **Top Movers Tabs**: Filter by *All*, *Watchlist*, *Top Gainers*, *Top Losers*, and *Volatility*.
- **Sector Filtering**: Filter by 9 industry sectors (Banking, Pharma, Textiles, Engineering, Energy, Insurance, Mutual Funds, Food, IT).

### 2. ⚔️ Multi-Stock Performance Comparison
- **Normalized Growth Chart**: Select 2 or 3 stocks (e.g. `GP` vs. `SQURPHARMA` vs. `BATBC`) to compare relative performance from a `0%` baseline.
- **Interactive Dates**: Includes date labels on the X-axis and exact date tooltips.

### 3. 📊 Technical Indicators & Advanced Charts
- **Candlestick / Line View**: Toggle between smooth gradient Line Charts and Candlestick OHLC bars.
- **20-Day SMA Overlay**: Overlays 20-day Simple Moving Average trendline on price charts.
- **14-Day RSI Gauge**: Calculates Relative Strength Index (*Oversold <30*, *Neutral 30–70*, *Overbought >70*).
- **Timeframe Range Filters**: Slices history across `1D`, `1W`, `1M`, `6M`, `1Y`, and `ALL` (2-year data).

### 4. 💼 Portfolio & Asset Allocation Tracker
- **P&L Calculations**: Real-time tracking of total portfolio value, total cost, net BDT gain/loss, and percentage return.
- **Asset Allocation Pie Chart**: Visual breakdown of portfolio diversification by holding.
- **CSV Data Export**: Export Portfolio P&L and Stock History to downloadable CSV reports.

### 5. 🔔 Custom Price Alerts & Settings
- **Price Threshold Triggers**: Set price alerts (e.g., *"Alert when SQURPHARMA drops below ৳210"*).
- **Theme Switcher**: Dynamic Dark Slate theme and Light mode toggle.

---

## 🚀 Quickstart Guide

```bash
# Clone the repository
git clone https://github.com/your-username/dse_app.git
cd dse_app

# Install Flutter dependencies
flutter pub get

# Run on Web Server
flutter run -d web-server --web-port=3000
```

Open **[http://localhost:3000](http://localhost:3000)** in your browser!

---

## 🛠️ Architecture

- **State Management**: `StatefulWidget` with `Provider` & `SharedPreferences` local storage.
- **Charting Engine**: `fl_chart`
- **Networking**: `http`, `web_socket_channel`

---

## 📄 License

Distributed under the [MIT License](LICENSE).
