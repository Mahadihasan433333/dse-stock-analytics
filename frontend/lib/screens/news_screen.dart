import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';

class NewsItem {
  final String id;
  final String ticker;
  final String title;
  final String date;
  final String category;

  NewsItem({
    required this.id,
    required this.ticker,
    required this.title,
    required this.date,
    required this.category,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) => NewsItem(
        id: json['id'] ?? '',
        ticker: json['ticker'] ?? '',
        title: json['title'] ?? '',
        date: json['date'] ?? '',
        category: json['category'] ?? '',
      );
}

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  late Future<List<NewsItem>> _newsFuture;
  String _selectedCategory = 'All News';

  final List<String> _categories = [
    'All News',
    'Dividend Announcement',
    'Financial Disclosure',
    'Corporate Event',
  ];

  @override
  void initState() {
    super.initState();
    _newsFuture = _fetchMarketNews();
  }

  Future<List<NewsItem>> _fetchMarketNews() async {
    final response = await http.get(Uri.parse('http://127.0.0.1:8000/api/news'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> list = data['news'];
      return list.map((item) => NewsItem.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load news');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DSE Market News & Announcements'),
      ),
      body: Column(
        children: [
          // Category Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    selected: isSelected,
                    showCheckmark: false,
                    label: Text(cat),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    backgroundColor: AppTheme.surfaceDark,
                    selectedColor: AppTheme.primaryAccent,
                    side: BorderSide(color: isSelected ? AppTheme.primaryAccent : AppTheme.surfaceBorder),
                    onSelected: (val) {
                      setState(() => _selectedCategory = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: FutureBuilder<List<NewsItem>>(
              future: _newsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent));
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text('Failed to load market news: ${snapshot.error}', style: const TextStyle(color: AppTheme.textSecondary)),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No announcements found.', style: TextStyle(color: AppTheme.textSecondary)));
                }

                var filtered = snapshot.data!;
                if (_selectedCategory != 'All News') {
                  filtered = filtered.where((n) => n.category == _selectedCategory).toList();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryAccent.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppTheme.primaryAccent.withValues(alpha: 0.4)),
                                  ),
                                  child: Text(
                                    item.ticker,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryAccent, fontSize: 12),
                                  ),
                                ),
                                Text(item.date, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.title,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.bgDark,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: AppTheme.surfaceBorder),
                                  ),
                                  child: Text(item.category, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                ),
                                const Text('Official DSE Disclosure ➔', style: TextStyle(fontSize: 11, color: AppTheme.primaryAccent, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
