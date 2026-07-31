import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PriceAlert {
  final String ticker;
  final double targetPrice;
  final bool isAbove; // true: alert when LTP >= target; false: alert when LTP <= target

  PriceAlert({
    required this.ticker,
    required this.targetPrice,
    required this.isAbove,
  });

  Map<String, dynamic> toJson() => {
        'ticker': ticker,
        'targetPrice': targetPrice,
        'isAbove': isAbove,
      };

  factory PriceAlert.fromJson(Map<String, dynamic> json) => PriceAlert(
        ticker: json['ticker'] as String,
        targetPrice: (json['targetPrice'] as num).toDouble(),
        isAbove: json['isAbove'] as bool,
      );
}

class PriceAlertService {
  static const String _key = 'price_alerts';

  static Future<List<PriceAlert>> loadAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data == null || data.isEmpty) return [];

    try {
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((item) => PriceAlert.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> addAlert(String ticker, double targetPrice, bool isAbove) async {
    final alerts = await loadAlerts();
    alerts.add(PriceAlert(
      ticker: ticker.toUpperCase(),
      targetPrice: targetPrice,
      isAbove: isAbove,
    ));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(alerts.map((a) => a.toJson()).toList()));
  }

  static Future<void> deleteAlert(int index) async {
    final alerts = await loadAlerts();
    if (index >= 0 && index < alerts.length) {
      alerts.removeAt(index);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, json.encode(alerts.map((a) => a.toJson()).toList()));
    }
  }
}
