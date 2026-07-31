import 'package:flutter/material.dart';
import '../services/price_alert_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<PriceAlert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _isLoading = true);
    final items = await PriceAlertService.loadAlerts();
    setState(() {
      _alerts = items;
      _isLoading = false;
    });
  }

  Future<void> _deleteAlert(int index) async {
    await PriceAlertService.deleteAlert(index);
    _loadAlerts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Alert Center'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Theme Setting Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.surfaceBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.dark_mode_rounded, color: AppTheme.primaryAccent),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
                          Text('Dark Slate theme for low-light trading', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: widget.isDarkMode,
                    activeThumbColor: AppTheme.primaryAccent,
                    onChanged: widget.onThemeChanged,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text('Active Price Threshold Alerts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 12),

            // Active Price Alerts List
            _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent))
                : _alerts.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceDark,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.surfaceBorder),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.notifications_none_rounded, size: 40, color: AppTheme.textSecondary),
                            SizedBox(height: 8),
                            Text('No active price alerts set.', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                            Text('Set price triggers from any Stock Detail screen.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _alerts.length,
                        itemBuilder: (context, index) {
                          final alert = _alerts[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: alert.isAbove ? AppTheme.gainerBg : AppTheme.loserBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  alert.isAbove ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                  color: alert.isAbove ? AppTheme.gainerGreen : AppTheme.loserRed,
                                  size: 20,
                                ),
                              ),
                              title: Text(alert.ticker, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                              subtitle: Text(
                                'Alert when LTP is ${alert.isAbove ? ">= " : "<= "}৳${alert.targetPrice.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.textSecondary),
                                onPressed: () => _deleteAlert(index),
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
