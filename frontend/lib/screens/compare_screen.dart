import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/stock.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class CompareScreen extends StatefulWidget {
  final List<Stock> liveStocks;

  const CompareScreen({super.key, required this.liveStocks});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final List<String> _selectedTickers = ['GP', 'SQURPHARMA'];
  Map<String, List<Stock>> _historyData = {};
  bool _isLoading = true;

  final List<Color> _lineColors = [
    AppTheme.primaryAccent,
    AppTheme.gainerGreen,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    _fetchComparisonHistory();
  }

  Future<void> _fetchComparisonHistory() async {
    setState(() => _isLoading = true);
    Map<String, List<Stock>> temp = {};

    for (var ticker in _selectedTickers) {
      try {
        final history = await ApiService.fetchStockHistory(ticker);
        temp[ticker] = history;
      } catch (_) {
        temp[ticker] = [];
      }
    }

    setState(() {
      _historyData = temp;
      _isLoading = false;
    });
  }

  void _addTicker(String ticker) {
    if (!_selectedTickers.contains(ticker) && _selectedTickers.length < 3) {
      setState(() {
        _selectedTickers.add(ticker);
      });
      _fetchComparisonHistory();
    }
  }

  void _removeTicker(String ticker) {
    if (_selectedTickers.length > 1) {
      setState(() {
        _selectedTickers.remove(ticker);
      });
      _fetchComparisonHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Performance Comparison'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected Tickers Header Chips
            Row(
              children: [
                const Text('Selected:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: _selectedTickers.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final ticker = entry.value;
                      final color = _lineColors[idx % _lineColors.length];

                      return Chip(
                        avatar: CircleAvatar(backgroundColor: color, radius: 6),
                        label: Text(ticker, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                        backgroundColor: AppTheme.surfaceDark,
                        side: BorderSide(color: color),
                        deleteIcon: _selectedTickers.length > 1 ? const Icon(Icons.close, size: 16) : null,
                        onDeleted: _selectedTickers.length > 1 ? () => _removeTicker(ticker) : null,
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Quick Add Ticker Dropdown
            if (_selectedTickers.length < 3) ...[
              PopupMenuButton<String>(
                onSelected: _addTicker,
                itemBuilder: (context) {
                  return widget.liveStocks
                      .where((s) => !_selectedTickers.contains(s.ticker))
                      .take(15)
                      .map((s) => PopupMenuItem(
                            value: s.ticker,
                            child: Text('+ Compare ${s.ticker}'),
                          ))
                      .toList();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.surfaceBorder),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 18, color: AppTheme.primaryAccent),
                      SizedBox(width: 6),
                      Text('Add Stock to Compare', style: TextStyle(color: AppTheme.primaryAccent, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Normalized Comparison Chart Container
            Container(
              height: 280,
              padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.surfaceBorder),
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent))
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (val) => const FlLine(color: AppTheme.surfaceBorder, strokeWidth: 1),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              interval: ((_historyData[_selectedTickers.first]?.length ?? 20) / 4).clamp(1.0, 100.0),
                              getTitlesWidget: (value, meta) {
                                final firstTicker = _selectedTickers.first;
                                final history = _historyData[firstTicker] ?? [];
                                final index = value.toInt();
                                if (index >= 0 && index < history.length) {
                                  final dateStr = history[index].formattedDate;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      dateStr,
                                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (touchedSpots) {
                              final firstTicker = _selectedTickers.first;
                              final history = _historyData[firstTicker] ?? [];

                              return touchedSpots.map((spot) {
                                final index = spot.x.toInt();
                                String dateStr = '';
                                if (index >= 0 && index < history.length) {
                                  dateStr = history[index].formattedDate;
                                }
                                final ticker = _selectedTickers[spot.barIndex % _selectedTickers.length];
                                final pct = spot.y;
                                final isFirstInSpot = spot.barIndex == 0;

                                return LineTooltipItem(
                                  '${isFirstInSpot && dateStr.isNotEmpty ? "$dateStr\n" : ""}$ticker: ${pct >= 0 ? "+" : ""}${pct.toStringAsFixed(2)}%',
                                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                );
                              }).toList();
                            },
                          ),
                        ),
                        lineBarsData: _selectedTickers.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final ticker = entry.value;
                          final history = _historyData[ticker] ?? [];
                          final color = _lineColors[idx % _lineColors.length];

                          if (history.isEmpty) {
                            return LineChartBarData(spots: [const FlSpot(0, 0)], color: color);
                          }

                          final basePrice = history.first.ltp > 0 ? history.first.ltp : 1.0;
                          final List<FlSpot> spots = history.asMap().entries.map((hEntry) {
                            final i = hEntry.key.toDouble();
                            final p = hEntry.value.ltp;
                            final pctGain = ((p - basePrice) / basePrice) * 100;
                            return FlSpot(i, pctGain);
                          }).toList();

                          return LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: color,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                          );
                        }).toList(),
                      ),
                    ),
            ),

            const SizedBox(height: 24),
            const Text('Performance Breakdown (Normalized % Return)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 12),

            // Performance Cards
            ..._selectedTickers.asMap().entries.map((entry) {
              final idx = entry.key;
              final ticker = entry.value;
              final history = _historyData[ticker] ?? [];
              final color = _lineColors[idx % _lineColors.length];

              double firstP = history.isNotEmpty ? history.first.ltp : 0.0;
              double lastP = history.isNotEmpty ? history.last.ltp : 0.0;
              double pctChange = firstP > 0 ? ((lastP - firstP) / firstP) * 100 : 0.0;
              bool isPos = pctChange >= 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 40,
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ticker, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                            Text('Initial: ৳${firstP.toStringAsFixed(1)} ➔ Current: ৳${lastP.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPos ? AppTheme.gainerBg : AppTheme.loserBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${isPos ? "+" : ""}${pctChange.toStringAsFixed(2)}%',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isPos ? AppTheme.gainerGreen : AppTheme.loserRed),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
