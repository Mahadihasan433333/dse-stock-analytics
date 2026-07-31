import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/portfolio_item.dart';
import '../models/stock.dart';
import '../services/portfolio_service.dart';
import '../services/csv_export_service.dart';
import '../theme/app_theme.dart';

class PortfolioScreen extends StatefulWidget {
  final List<Stock> liveStocks;

  const PortfolioScreen({super.key, required this.liveStocks});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  List<PortfolioItem> _holdings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPortfolioData();
  }

  Future<void> _loadPortfolioData() async {
    setState(() => _isLoading = true);
    final items = await PortfolioService.loadPortfolio();
    setState(() {
      _holdings = items;
      _isLoading = false;
    });
  }

  double _getLtp(String ticker) {
    final match = widget.liveStocks.firstWhere(
      (s) => s.ticker.toUpperCase() == ticker.toUpperCase(),
      orElse: () => Stock(ticker: ticker, ltp: 0.0, high: 0.0, low: 0.0, close: 0.0, change: 0.0),
    );
    return match.ltp;
  }

  void _showAddHoldingDialog() {
    final tickerController = TextEditingController();
    final sharesController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.add_chart_rounded, color: AppTheme.primaryAccent),
              SizedBox(width: 10),
              Text('Add Stock Holding', style: TextStyle(color: AppTheme.textPrimary, fontSize: 18)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tickerController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Ticker (e.g. GP, BATBC)',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.surfaceBorder)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryAccent)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sharesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Number of Shares',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.surfaceBorder)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryAccent)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Buy Price Per Share (৳)',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.surfaceBorder)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryAccent)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final ticker = tickerController.text.trim().toUpperCase();
                final shares = int.tryParse(sharesController.text.trim()) ?? 0;
                final price = double.tryParse(priceController.text.trim()) ?? 0.0;

                if (ticker.isNotEmpty && shares > 0 && price > 0) {
                  final updated = await PortfolioService.addOrUpdateHolding(ticker, shares, price);
                  setState(() {
                    _holdings = updated;
                  });
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Add Holding', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _exportPortfolioCsv() {
    final csvData = CsvExportService.generatePortfolioCsv(_holdings, widget.liveStocks);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.download_rounded, color: AppTheme.gainerGreen),
            SizedBox(width: 10),
            Text('Export Portfolio CSV', style: TextStyle(color: AppTheme.textPrimary, fontSize: 18)),
          ],
        ),
        content: SelectableText(
          csvData,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: AppTheme.primaryAccent)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteHolding(String ticker) async {
    final updated = await PortfolioService.deleteHolding(ticker);
    setState(() {
      _holdings = updated;
    });
  }

  List<PieChartSectionData> _generatePieSections(double totalValue) {
    if (totalValue <= 0 || _holdings.isEmpty) return [];

    final colors = [
      AppTheme.primaryAccent,
      AppTheme.gainerGreen,
      Colors.amber,
      Colors.cyan,
      Colors.purpleAccent,
      Colors.orangeAccent,
    ];

    return _holdings.asMap().entries.map((entry) {
      final idx = entry.key;
      final item = entry.value;
      final ltp = _getLtp(item.ticker);
      final val = item.currentValue(ltp > 0 ? ltp : item.buyPrice);
      final pct = (val / totalValue) * 100;
      final color = colors[idx % colors.length];

      return PieChartSectionData(
        color: color,
        value: val,
        title: '${item.ticker}\n${pct.toStringAsFixed(0)}%',
        radius: 50,
        titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent));
    }

    double totalCost = 0.0;
    double totalValue = 0.0;

    for (var item in _holdings) {
      final ltp = _getLtp(item.ticker);
      totalCost += item.totalCost;
      totalValue += item.currentValue(ltp > 0 ? ltp : item.buyPrice);
    }

    final totalPnL = totalValue - totalCost;
    final pnlPercentage = totalCost > 0 ? (totalPnL / totalCost) * 100 : 0.0;
    final isProfitable = totalPnL >= 0;
    final statusColor = isProfitable ? AppTheme.gainerGreen : AppTheme.loserRed;
    final statusBg = isProfitable ? AppTheme.gainerBg : AppTheme.loserBg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio & Asset Allocation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: _exportPortfolioCsv,
            tooltip: 'Export CSV',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Portfolio Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.surfaceBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL PORTFOLIO VALUE',
                        style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, letterSpacing: 1),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '${isProfitable ? "+" : ""}${pnlPercentage.toStringAsFixed(2)}%',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '৳${totalValue.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Invested', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          const SizedBox(height: 2),
                          Text('৳${totalCost.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Total Profit/Loss', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            '${isProfitable ? "+" : ""}৳${totalPnL.toStringAsFixed(2)}',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: statusColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Asset Allocation Pie Chart (If holdings exist)
            if (_holdings.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text('Asset Allocation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(height: 12),
              Container(
                height: 180,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.surfaceBorder),
                ),
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: 35,
                    sections: _generatePieSections(totalValue),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your Holdings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _showAddHoldingDialog,
                  icon: const Icon(Icons.add, size: 18, color: Colors.white),
                  label: const Text('Add Stock', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Holdings List
            _holdings.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.surfaceBorder),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined, size: 48, color: AppTheme.textSecondary),
                        const SizedBox(height: 12),
                        const Text(
                          'No stock holdings recorded yet.',
                          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap "Add Stock" to log your purchased shares.',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _holdings.length,
                    itemBuilder: (context, index) {
                      final item = _holdings[index];
                      final ltp = _getLtp(item.ticker);
                      final effectiveLtp = ltp > 0 ? ltp : item.buyPrice;
                      final pnl = item.totalPnL(effectiveLtp);
                      final pnlPct = item.pnlPercentage(effectiveLtp);
                      final isGainer = pnl >= 0;
                      final itemColor = isGainer ? AppTheme.gainerGreen : AppTheme.loserRed;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppTheme.bgDark,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.surfaceBorder),
                                ),
                                child: Center(
                                  child: Text(
                                    item.ticker.substring(0, item.ticker.length > 2 ? 2 : item.ticker.length),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryAccent),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.ticker, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.shares} Shares @ ৳${item.buyPrice.toStringAsFixed(1)}',
                                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                    ),
                                    Text(
                                      'LTP: ৳${effectiveLtp.toStringAsFixed(1)}',
                                      style: const TextStyle(fontSize: 11, color: AppTheme.primaryAccent),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '৳${item.currentValue(effectiveLtp).toStringAsFixed(1)}',
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isGainer ? AppTheme.gainerBg : AppTheme.loserBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '${isGainer ? "+" : ""}৳${pnl.toStringAsFixed(1)} (${isGainer ? "+" : ""}${pnlPct.toStringAsFixed(1)}%)',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: itemColor),
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.textSecondary, size: 20),
                                onPressed: () => _deleteHolding(item.ticker),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
