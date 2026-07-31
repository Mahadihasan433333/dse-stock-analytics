class RsiResult {
  final double rsi;
  final String status;

  RsiResult({required this.rsi, required this.status});
}

class TechnicalAnalysis {
  static RsiResult calculateRsi(List<double> prices, {int period = 14}) {
    if (prices.length <= period) {
      return RsiResult(rsi: 50.0, status: 'Neutral (50.0)');
    }

    double gains = 0.0;
    double losses = 0.0;

    for (int i = 1; i <= period; i++) {
      double diff = prices[i] - prices[i - 1];
      if (diff >= 0) {
        gains += diff;
      } else {
        losses += diff.abs();
      }
    }

    double avgGain = gains / period;
    double avgLoss = losses / period;

    for (int i = period + 1; i < prices.length; i++) {
      double diff = prices[i] - prices[i - 1];
      if (diff >= 0) {
        avgGain = (avgGain * (period - 1) + diff) / period;
        avgLoss = (avgLoss * (period - 1)) / period;
      } else {
        avgGain = (avgGain * (period - 1)) / period;
        avgLoss = (avgLoss * (period - 1) + diff.abs()) / period;
      }
    }

    if (avgLoss == 0) {
      return RsiResult(rsi: 100.0, status: 'Overbought (100.0)');
    }

    double rs = avgGain / avgLoss;
    double rsi = 100 - (100 / (1 + rs));
    rsi = rsi.clamp(0.0, 100.0);

    String status;
    if (rsi < 30) {
      status = 'Oversold (${rsi.toStringAsFixed(1)})';
    } else if (rsi > 70) {
      status = 'Overbought (${rsi.toStringAsFixed(1)})';
    } else {
      status = 'Neutral (${rsi.toStringAsFixed(1)})';
    }

    return RsiResult(rsi: rsi, status: status);
  }

  static List<double> calculateSma(List<double> prices, {int period = 20}) {
    List<double> sma = [];
    for (int i = 0; i < prices.length; i++) {
      if (i < period - 1) {
        sma.add(prices[i]);
      } else {
        double sum = 0.0;
        for (int j = i - period + 1; j <= i; j++) {
          sum += prices[j];
        }
        sma.add(sum / period);
      }
    }
    return sma;
  }
}
