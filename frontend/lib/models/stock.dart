class Stock {
  final String ticker;
  final double ltp;
  final double high;
  final double low;
  final double close;
  final double change;
  final String? timestamp;

  Stock({
    required this.ticker,
    required this.ltp,
    required this.high,
    required this.low,
    required this.close,
    required this.change,
    this.timestamp,
  });

  String get formattedDate {
    if (timestamp == null || timestamp!.isEmpty) return '';
    try {
      final dt = DateTime.parse(timestamp!);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[dt.month - 1]} ${dt.day}';
    } catch (_) {
      return timestamp!.split('T').first;
    }
  }

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      ticker: json['ticker'] ?? '',
      ltp: (json['ltp'] as num).toDouble(),
      high: (json['high'] as num).toDouble(),
      low: (json['low'] as num).toDouble(),
      close: (json['close'] as num).toDouble(),
      change: (json['change'] as num).toDouble(),
      timestamp: json['timestamp'] as String?,
    );
  }
}