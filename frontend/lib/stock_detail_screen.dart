import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'models/stock.dart';
import 'services/api_service.dart';
import 'services/csv_export_service.dart';
import 'services/price_alert_service.dart';
import 'utils/technical_analysis.dart';
import 'theme/app_theme.dart';

class StockDetailScreen extends StatefulWidget {
  final Stock stock;

  const StockDetailScreen({super.key, required this.stock});

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  late Future<List<Stock>> _historyFuture;
  String _selectedTimeframe = '1M'; // '1D', '1W', '1M', '6M', '1Y', 'ALL'
  bool _isCandlestickView = false;

  @override
  void initState() {
    super.initState();
    _historyFuture = ApiService.fetchStockHistory(widget.stock.ticker);
  }

  void _showSetAlertDialog() {
    final priceController = TextEditingController(text: widget.stock.ltp.toString());
    bool isAbove = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.add_alert_rounded, color: Colors.amber),
              SizedBox(width: 10),
              Text('Set Price Alert', style: TextStyle(color: AppTheme.textPrimary, fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Alert me when ${widget.stock.ticker} price is:', style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Rises Above (>=)'),
                    selected: isAbove,
                    selectedColor: AppTheme.gainerGreen,
                    onSelected: (val) => setDialogState(() => isAbove = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Drops Below (<=)'),
                    selected: !isAbove,
                    selectedColor: AppTheme.loserRed,
                    onSelected: (val) => setDialogState(() => isAbove = false),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Target Price (৳)',
                  labelStyle: TextStyle(color: AppTheme.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.surfaceBorder)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryAccent)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryAccent),
              onPressed: () async {
                final target = double.tryParse(priceController.text.trim()) ?? 0.0;
                if (target > 0) {
                  await PriceAlertService.addAlert(widget.stock.ticker, target, isAbove);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Price alert set for ${widget.stock.ticker} at ৳$target')),
                    );
                  }
                }
              },
              child: const Text('Set Alert', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _exportHistoryCsv(List<Stock> history) {
    final csvData = CsvExportService.generateStockHistoryCsv(widget.stock.ticker, history);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Export ${widget.stock.ticker} History CSV', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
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

  List<Stock> _filterHistoryByTimeframe(List<Stock> fullHistory) {
    if (fullHistory.isEmpty) return [];
    final len = fullHistory.length;

    if (_selectedTimeframe == '1D') {
      return fullHistory.skip((len - 2).clamp(0, len)).toList();
    } else if (_selectedTimeframe == '1W') {
      return fullHistory.skip((len - 5).clamp(0, len)).toList();
    } else if (_selectedTimeframe == '1M') {
      return fullHistory.skip((len - 22).clamp(0, len)).toList();
    } else if (_selectedTimeframe == '6M') {
      return fullHistory.skip((len - 130).clamp(0, len)).toList();
    } else if (_selectedTimeframe == '1Y') {
      return fullHistory.skip((len - 260).clamp(0, len)).toList();
    }
    return fullHistory; // 'ALL' -> complete history
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = widget.stock.change >= 0;
    final themeColor = isPositive ? AppTheme.gainerGreen : AppTheme.loserRed;
    final themeBg = isPositive ? AppTheme.gainerBg : AppTheme.loserBg;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.stock.ticker),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alert_outlined),
            onPressed: _showSetAlertDialog,
            tooltip: 'Set Price Alert',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Price & Change Hero Card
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
                  const Text('LATEST TRADING PRICE', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '৳${widget.stock.ltp}',
                        style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: themeBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: themeColor.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            Icon(isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: themeColor, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${isPositive ? "+" : ""}${widget.stock.change}',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: themeColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price Chart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(_isCandlestickView ? Icons.show_chart_rounded : Icons.candlestick_chart_rounded),
                      color: AppTheme.primaryAccent,
                      onPressed: () {
                        setState(() {
                          _isCandlestickView = !_isCandlestickView;
                        });
                      },
                      tooltip: _isCandlestickView ? 'Line Chart' : 'Candlestick View',
                    ),
                    FutureBuilder<List<Stock>>(
                      future: _historyFuture,
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                          return IconButton(
                            icon: const Icon(Icons.file_download_outlined, color: AppTheme.textSecondary),
                            onPressed: () => _exportHistoryCsv(snapshot.data!),
                            tooltip: 'Export CSV',
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Timeframe Selectors
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['1D', '1W', '1M', '6M', '1Y', 'ALL'].map((tf) {
                  final isSelected = _selectedTimeframe == tf;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: ChoiceChip(
                      selected: isSelected,
                      showCheckmark: false,
                      label: Text(tf),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      backgroundColor: AppTheme.surfaceDark,
                      selectedColor: AppTheme.primaryAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (val) {
                        setState(() => _selectedTimeframe = tf);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Chart Container
            Container(
              height: 250,
              padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.surfaceBorder),
              ),
              child: FutureBuilder<List<Stock>>(
                future: _historyFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent));
                  } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text('No historical chart data available.', style: TextStyle(color: AppTheme.textSecondary)),
                    );
                  }

                  final filteredHistory = _filterHistoryByTimeframe(snapshot.data!);
                  final allPrices = filteredHistory.map((s) => s.ltp).toList();
                  final smaPrices = TechnicalAnalysis.calculateSma(allPrices);

                  final List<FlSpot> spots = filteredHistory.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.ltp);
                  }).toList();

                  final List<FlSpot> smaSpots = smaPrices.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value);
                  }).toList();

                  final double minY = filteredHistory.map((s) => s.ltp).reduce((a, b) => a < b ? a : b) * 0.98;
                  final double maxY = filteredHistory.map((s) => s.ltp).reduce((a, b) => a > b ? a : b) * 1.02;

                  return LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => const FlLine(color: AppTheme.surfaceBorder, strokeWidth: 1),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 22,
                            interval: (filteredHistory.length / 4).clamp(1.0, 100.0),
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index >= 0 && index < filteredHistory.length) {
                                final dateStr = filteredHistory[index].formattedDate;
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
                      minX: 0,
                      maxX: (filteredHistory.length - 1).toDouble(),
                      minY: minY,
                      maxY: maxY,
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              final index = spot.x.toInt();
                              String dateStr = '';
                              if (index >= 0 && index < filteredHistory.length) {
                                dateStr = filteredHistory[index].formattedDate;
                              }
                              final label = spot.barIndex == 0 ? 'LTP' : '20-SMA';
                              return LineTooltipItem(
                                '$label (${dateStr.isNotEmpty ? "$dateStr, " : ""}): ৳${spot.y.toStringAsFixed(2)}',
                                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              );
                            }).toList();
                          },
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: !_isCandlestickView,
                          color: themeColor,
                          barWidth: _isCandlestickView ? 5 : 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(show: _isCandlestickView),
                          belowBarData: BarAreaData(
                            show: !_isCandlestickView,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                themeColor.withValues(alpha: 0.35),
                                themeColor.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                        // 20-Day SMA Trendline Overlay
                        LineChartBarData(
                          spots: smaSpots,
                          isCurved: true,
                          color: Colors.amber,
                          barWidth: 2,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),
            const Text('Technical Analysis & Key Metrics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 12),

            // Key Metrics & Technical Grid
            FutureBuilder<List<Stock>>(
              future: _historyFuture,
              builder: (context, snapshot) {
                final history = snapshot.data ?? [];
                final prices = history.map((s) => s.ltp).toList();
                final rsi = TechnicalAnalysis.calculateRsi(prices);

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                  children: [
                    _buildStatTile('24H High', '৳${widget.stock.high}', Icons.arrow_upward_rounded, AppTheme.gainerGreen),
                    _buildStatTile('24H Low', '৳${widget.stock.low}', Icons.arrow_downward_rounded, AppTheme.loserRed),
                    _buildStatTile('14D RSI Gauge', rsi.status, Icons.speed_rounded, rsi.rsi > 70 ? AppTheme.loserRed : (rsi.rsi < 30 ? AppTheme.gainerGreen : AppTheme.primaryAccent)),
                    _buildStatTile('Close Price', '৳${widget.stock.close}', Icons.lock_clock_rounded, AppTheme.primaryAccent),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}