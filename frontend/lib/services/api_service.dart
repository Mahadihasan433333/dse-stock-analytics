import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock.dart';

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8000/api"; 

  static Future<List<Stock>> fetchLiveStocks() async {
    final response = await http.get(Uri.parse('$baseUrl/stocks'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> stocksJson = data['data'];
      return stocksJson.map((json) => Stock.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load stock data');
    }
  }

  // NEW METHOD: Fetches the historical data for the chart
  static Future<List<Stock>> fetchStockHistory(String ticker) async {
    final response = await http.get(Uri.parse('$baseUrl/stocks/$ticker/history'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> historyJson = data['history'];
      
      return historyJson.map((json) => Stock(
        ticker: ticker, 
        ltp: (json['ltp'] as num).toDouble(),
        high: (json['high'] as num).toDouble(),
        low: (json['low'] as num).toDouble(),
        close: (json['close'] as num).toDouble(),
        change: (json['change'] as num).toDouble(),
        timestamp: json['timestamp'] as String?,
      )).toList();
    } else {
      throw Exception('Failed to load history for $ticker');
    }
  }
}