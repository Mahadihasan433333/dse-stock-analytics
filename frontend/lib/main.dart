import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'stock_detail_screen.dart';
import 'models/stock.dart';
import 'services/api_service.dart';
import 'services/websocket_service.dart';
import 'screens/portfolio_screen.dart';
import 'screens/compare_screen.dart';
import 'screens/news_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';
import 'utils/sector_helper.dart';

void main() {
  runApp(const DseApp());
}

class DseApp extends StatefulWidget {
  const DseApp({super.key});

  @override
  State<DseApp> createState() => _DseAppState();
}

class _DseAppState extends State<DseApp> {
  bool _isDarkMode = true;

  void _toggleTheme(bool isDark) {
    setState(() {
      _isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DSE Stock Analytics',
      theme: _isDarkMode ? AppTheme.darkTheme : ThemeData.light(useMaterial3: true),
      home: MainNavigationScreen(
        isDarkMode: _isDarkMode,
        onThemeChanged: _toggleTheme,
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const MainNavigationScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late Future<List<Stock>> _stocksFuture;
  final WebSocketService _wsService = WebSocketService();
  StreamSubscription<List<Stock>>? _wsSubscription;
  List<Stock> _liveWsStocks = [];

  @override
  void initState() {
    super.initState();
    _stocksFuture = ApiService.fetchLiveStocks();

    // Connect WebSocket real-time price feed
    _wsService.connect();
    _wsSubscription = _wsService.stream.listen((stocks) {
      if (mounted) {
        setState(() {
          _liveWsStocks = stocks;
        });
      }
    });
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    _wsService.dispose();
    super.dispose();
  }

  void _refreshData() {
    setState(() {
      _stocksFuture = ApiService.fetchLiveStocks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Stock>>(
      future: _stocksFuture,
      builder: (context, snapshot) {
        final baseStocks = snapshot.data ?? [];
        final liveStocks = _liveWsStocks.isNotEmpty ? _liveWsStocks : baseStocks;

        final screens = [
          MarketScreen(
            stocks: liveStocks,
            onRefresh: _refreshData,
          ),
          CompareScreen(liveStocks: liveStocks),
          PortfolioScreen(liveStocks: liveStocks),
          const NewsScreen(),
          SettingsScreen(
            isDarkMode: widget.isDarkMode,
            onThemeChanged: widget.onThemeChanged,
          ),
        ];

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            backgroundColor: AppTheme.surfaceDark,
            selectedItemColor: AppTheme.primaryAccent,
            unselectedItemColor: AppTheme.textSecondary,
            type: BottomNavigationBarType.fixed,
            elevation: 8,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.show_chart_rounded),
                label: 'Market',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.compare_arrows_rounded),
                label: 'Compare',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_wallet_rounded),
                label: 'Portfolio',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.newspaper_rounded),
                label: 'News',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}

class MarketScreen extends StatefulWidget {
  final List<Stock> stocks;
  final VoidCallback onRefresh;

  const MarketScreen({
    super.key,
    required this.stocks,
    required this.onRefresh,
  });

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String _searchQuery = '';
  List<String> _watchlist = [];
  String _selectedTab = 'All';
  String _selectedSector = SectorHelper.allSectors;

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _watchlist = prefs.getStringList('watchlist') ?? [];
    });
  }

  Future<void> _toggleWatchlist(String ticker) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_watchlist.contains(ticker)) {
        _watchlist.remove(ticker);
      } else {
        _watchlist.add(ticker);
      }
      prefs.setStringList('watchlist', _watchlist);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stocks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('DSE Live Market')),
        body: const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent)),
      );
    }

    final allStocks = widget.stocks;
    final gainersCount = allStocks.where((s) => s.change > 0).length;
    final losersCount = allStocks.where((s) => s.change < 0).length;

    var filteredStocks = List<Stock>.from(allStocks);

    if (_selectedTab == 'Top Gainers') {
      filteredStocks = filteredStocks.where((s) => s.change > 0).toList();
      filteredStocks.sort((a, b) => b.change.compareTo(a.change));
    } else if (_selectedTab == 'Top Losers') {
      filteredStocks = filteredStocks.where((s) => s.change < 0).toList();
      filteredStocks.sort((a, b) => a.change.compareTo(b.change));
    } else if (_selectedTab == 'Volatility') {
      filteredStocks.sort((a, b) => (b.high - b.low).compareTo(a.high - a.low));
    } else if (_selectedTab == 'Watchlist') {
      filteredStocks = filteredStocks.where((s) => _watchlist.contains(s.ticker)).toList();
    }

    if (_selectedSector != SectorHelper.allSectors) {
      filteredStocks = filteredStocks
          .where((s) => SectorHelper.getSector(s.ticker) == _selectedSector)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      filteredStocks = filteredStocks
          .where((s) => s.ticker.toUpperCase().contains(_searchQuery))
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryAccent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.bolt_rounded, color: AppTheme.gainerGreen, size: 22),
            ),
            const SizedBox(width: 12),
            const Text('DSE Stock Analytics'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: widget.onRefresh,
            tooltip: 'Refresh Market Data',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Market Summary Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.surfaceBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryStat('Total Listed', '${allStocks.length}', AppTheme.textPrimary),
                  Container(height: 28, width: 1, color: AppTheme.surfaceBorder),
                  _buildSummaryStat('Gainers 📈', '$gainersCount', AppTheme.gainerGreen),
                  Container(height: 28, width: 1, color: AppTheme.surfaceBorder),
                  _buildSummaryStat('Losers 📉', '$losersCount', AppTheme.loserRed),
                ],
              ),
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search ticker (e.g. GP, SQURPHARMA)...',
                hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary, size: 20),
                filled: true,
                fillColor: AppTheme.surfaceDark,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.surfaceBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.surfaceBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.primaryAccent, width: 1.5),
                ),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toUpperCase().trim();
                });
              },
            ),
          ),

          // Top Movers Tab Selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              children: [
                _buildTabChip('All', allStocks.length),
                const SizedBox(width: 6),
                _buildTabChip('Watchlist', _watchlist.length, icon: Icons.star_rounded),
                const SizedBox(width: 6),
                _buildTabChip('Top Gainers', gainersCount),
                const SizedBox(width: 6),
                _buildTabChip('Top Losers', losersCount),
                const SizedBox(width: 6),
                _buildTabChip('Volatility', allStocks.length),
              ],
            ),
          ),

          // Sector Filter Carousel
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: SectorHelper.sectors.map((sector) {
                final isSelected = _selectedSector == sector;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    selected: isSelected,
                    showCheckmark: false,
                    label: Text(sector),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    backgroundColor: AppTheme.bgDark,
                    selectedColor: AppTheme.primaryAccent.withValues(alpha: 0.8),
                    side: BorderSide(color: isSelected ? AppTheme.primaryAccent : AppTheme.surfaceBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    onSelected: (val) {
                      setState(() {
                        _selectedSector = sector;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),

          // Stock List
          Expanded(
            child: filteredStocks.isEmpty
                ? Center(
                    child: Text(
                      _selectedTab == 'Watchlist'
                          ? 'No bookmarked stocks yet.'
                          : 'No matching stocks found in $_selectedSector.',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: filteredStocks.length,
                    itemBuilder: (context, index) {
                      final stock = filteredStocks[index];
                      final isPositive = stock.change >= 0;
                      final isBookmarked = _watchlist.contains(stock.ticker);
                      final sectorName = SectorHelper.getSector(stock.ticker);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StockDetailScreen(stock: stock),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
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
                                      stock.ticker.substring(0, stock.ticker.length > 2 ? 2 : stock.ticker.length),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: AppTheme.primaryAccent,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            stock.ticker,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppTheme.bgDark,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: AppTheme.surfaceBorder),
                                            ),
                                            child: Text(
                                              sectorName,
                                              style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'H: ৳${stock.high} | L: ৳${stock.low}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    isBookmarked ? Icons.star_rounded : Icons.star_outline_rounded,
                                    color: isBookmarked ? Colors.amber : AppTheme.textSecondary,
                                    size: 22,
                                  ),
                                  onPressed: () => _toggleWatchlist(stock.ticker),
                                ),
                                const SizedBox(width: 4),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '৳${stock.ltp}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isPositive ? AppTheme.gainerBg : AppTheme.loserBg,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: isPositive ? AppTheme.gainerGreen.withValues(alpha: 0.3) : AppTheme.loserRed.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(
                                        '${isPositive ? "+" : ""}${stock.change}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isPositive ? AppTheme.gainerGreen : AppTheme.loserRed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildTabChip(String label, int count, {IconData? icon}) {
    final isSelected = _selectedTab == label;
    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      avatar: icon != null ? Icon(icon, size: 14, color: isSelected ? Colors.white : AppTheme.textSecondary) : null,
      label: Text('$label ($count)'),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 11,
      ),
      backgroundColor: AppTheme.surfaceDark,
      selectedColor: AppTheme.primaryAccent,
      side: BorderSide(color: isSelected ? AppTheme.primaryAccent : AppTheme.surfaceBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (val) {
        setState(() {
          _selectedTab = label;
        });
      },
    );
  }
}