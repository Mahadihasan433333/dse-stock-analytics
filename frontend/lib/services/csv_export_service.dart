import '../models/portfolio_item.dart';
import '../models/stock.dart';

class CsvExportService {
  static String generatePortfolioCsv(List<PortfolioItem> holdings, List<Stock> liveStocks) {
    final buffer = StringBuffer();
    buffer.writeln('Ticker,Shares,Buy Price (BDT),LTP (BDT),Current Value (BDT),P&L (BDT),P&L (%)');

    for (var item in holdings) {
      final match = liveStocks.firstWhere(
        (s) => s.ticker.toUpperCase() == item.ticker.toUpperCase(),
        orElse: () => Stock(ticker: item.ticker, ltp: item.buyPrice, high: 0, low: 0, close: 0, change: 0),
      );
      final ltp = match.ltp > 0 ? match.ltp : item.buyPrice;
      final val = item.currentValue(ltp);
      final pnl = item.totalPnL(ltp);
      final pnlPct = item.pnlPercentage(ltp);

      buffer.writeln(
        '${item.ticker},${item.shares},${item.buyPrice.toStringAsFixed(2)},${ltp.toStringAsFixed(2)},${val.toStringAsFixed(2)},${pnl.toStringAsFixed(2)},${pnlPct.toStringAsFixed(2)}%',
      );
    }

    return buffer.toString();
  }

  static String generateStockHistoryCsv(String ticker, List<Stock> history) {
    final buffer = StringBuffer();
    buffer.writeln('Ticker,LTP (BDT),High (BDT),Low (BDT),Close (BDT),Change (BDT)');

    for (var h in history) {
      buffer.writeln(
        '$ticker,${h.ltp.toStringAsFixed(2)},${h.high.toStringAsFixed(2)},${h.low.toStringAsFixed(2)},${h.close.toStringAsFixed(2)},${h.change.toStringAsFixed(2)}',
      );
    }

    return buffer.toString();
  }
}
