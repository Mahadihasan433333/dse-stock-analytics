import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/portfolio_item.dart';

class PortfolioService {
  static const String _key = 'portfolio_holdings';

  static Future<List<PortfolioItem>> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((item) => PortfolioItem.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> savePortfolio(List<PortfolioItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final String data = json.encode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_key, data);
  }

  static Future<List<PortfolioItem>> addOrUpdateHolding(String ticker, int shares, double buyPrice) async {
    final current = await loadPortfolio();
    final index = current.indexWhere((item) => item.ticker.toUpperCase() == ticker.toUpperCase());

    if (index >= 0) {
      // Average out buy price for existing ticker
      final existing = current[index];
      final newShares = existing.shares + shares;
      final newCost = existing.totalCost + (shares * buyPrice);
      final avgPrice = newShares > 0 ? (newCost / newShares) : 0.0;

      current[index] = PortfolioItem(
        ticker: ticker.toUpperCase(),
        shares: newShares,
        buyPrice: avgPrice,
      );
    } else {
      current.add(PortfolioItem(
        ticker: ticker.toUpperCase(),
        shares: shares,
        buyPrice: buyPrice,
      ));
    }

    await savePortfolio(current);
    return current;
  }

  static Future<List<PortfolioItem>> deleteHolding(String ticker) async {
    final current = await loadPortfolio();
    current.removeWhere((item) => item.ticker.toUpperCase() == ticker.toUpperCase());
    await savePortfolio(current);
    return current;
  }
}
