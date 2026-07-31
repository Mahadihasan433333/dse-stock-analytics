class PortfolioItem {
  final String ticker;
  final int shares;
  final double buyPrice;

  PortfolioItem({
    required this.ticker,
    required this.shares,
    required this.buyPrice,
  });

  double get totalCost => shares * buyPrice;

  double currentValue(double currentLtp) => shares * currentLtp;

  double totalPnL(double currentLtp) => currentValue(currentLtp) - totalCost;

  double pnlPercentage(double currentLtp) {
    if (totalCost == 0) return 0.0;
    return (totalPnL(currentLtp) / totalCost) * 100;
  }

  Map<String, dynamic> toJson() => {
        'ticker': ticker,
        'shares': shares,
        'buyPrice': buyPrice,
      };

  factory PortfolioItem.fromJson(Map<String, dynamic> json) => PortfolioItem(
        ticker: json['ticker'] as String,
        shares: json['shares'] as int,
        buyPrice: (json['buyPrice'] as num).toDouble(),
      );
}
