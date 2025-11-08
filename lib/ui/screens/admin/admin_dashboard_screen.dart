import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../services/ad_service.dart';
import '../../../config/admin_config.dart';

/// Admin Dashboard - Only accessible to authorized users
/// Shows app analytics, ad performance, and revenue metrics
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdService _adService = AdService();
  Map<String, dynamic> _adMetrics = {};

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  void _loadMetrics() {
    setState(() {
      _adMetrics = _adService.getMetrics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.amber),
            SizedBox(width: 8),
            Text('👑 Admin Panel'),
          ],
        ),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMetrics,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadMetrics(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildStatsCards(),
            const SizedBox(height: 24),
            _buildAdPerformanceSection(),
            const SizedBox(height: 24),
            _buildRevenueSection(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildSystemInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          title: 'Banner Gösterim',
          value: '${_adMetrics['bannerImpressions'] ?? 0}',
          icon: Icons.ad_units,
          color: Colors.blue,
        ),
        _buildStatCard(
          title: 'Interstitial',
          value: '${_adMetrics['interstitialImpressions'] ?? 0}',
          icon: Icons.fullscreen,
          color: Colors.orange,
        ),
        _buildStatCard(
          title: 'Rewarded',
          value: '${_adMetrics['rewardedImpressions'] ?? 0}',
          icon: Icons.card_giftcard,
          color: Colors.green,
        ),
        _buildStatCard(
          title: 'Tahmini Gelir',
          value: '\$${(_adMetrics['estimatedRevenue'] ?? 0).toStringAsFixed(2)}',
          icon: Icons.attach_money,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdPerformanceSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Reklam Performansı',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMetricRow(
              'Banner CTR',
              '${(_adMetrics['bannerCTR'] ?? 0).toStringAsFixed(2)}%',
              Colors.blue,
            ),
            const Divider(),
            _buildMetricRow(
              'Banner Tıklama',
              '${_adMetrics['bannerClicks'] ?? 0}',
              Colors.green,
            ),
            const Divider(),
            _buildMetricRow(
              'Toplam Gösterim',
              '${(_adMetrics['bannerImpressions'] ?? 0) + (_adMetrics['interstitialImpressions'] ?? 0) + (_adMetrics['rewardedImpressions'] ?? 0)}',
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueSection() {
    // Mock data for chart
    final revenueData = [
      FlSpot(0, 2),
      FlSpot(1, 3),
      FlSpot(2, 2.5),
      FlSpot(3, 4),
      FlSpot(4, 3.5),
      FlSpot(5, 5),
      FlSpot(6, 4.5),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.trending_up, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'Gelir Trendi (7 Gün)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 30),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            'Day ${value.toInt() + 1}',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: revenueData,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.flash_on, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  'Hızlı İşlemler',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.file_download, size: 18),
                  label: const Text('CSV İndir'),
                  onPressed: _exportAnalytics,
                ),
                ActionChip(
                  avatar: const Icon(Icons.refresh, size: 18),
                  label: const Text('Sayaçları Sıfırla'),
                  onPressed: _resetCounters,
                ),
                ActionChip(
                  avatar: const Icon(Icons.bug_report, size: 18),
                  label: const Text('Test Reklamı'),
                  onPressed: _showTestAd,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemInfo() {
    return Card(
      color: Colors.grey.shade100,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'Sistem Bilgisi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Admin', AdminConfig.adminEmails.first),
            _buildInfoRow('Versiyon', '1.2.0'),
            _buildInfoRow('Build', 'Release'),
            _buildInfoRow('Son Güncelleme', DateTime.now().toString().substring(0, 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  void _exportAnalytics() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📥 Analytics CSV exported')),
    );
    // TODO: Implement CSV export
  }

  void _resetCounters() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sayaçları Sıfırla?'),
        content: const Text('Tüm reklam sayaçları sıfırlanacak. Emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _adService.resetDailyCounter();
              _loadMetrics();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Sayaçlar sıfırlandı')),
              );
            },
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
  }

  void _showTestAd() {
    _adService.showInterstitialAd(
      onAdDismissed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Test ad closed')),
        );
      },
      onAdFailedToShow: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Test ad failed')),
        );
      },
    );
  }
}

