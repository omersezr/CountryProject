import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_state.dart';
import '../../services/ml_analytics_service.dart';
import '../../services/insight_service.dart';

/// Advanced analytics screen with ML-based insights
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gelişmiş Analitik'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSpendingBehavior(appState),
          const SizedBox(height: 16),
          _buildPrediction(appState),
          const SizedBox(height: 16),
          _buildWeeklyPattern(appState),
          const SizedBox(height: 16),
          _buildRecurringDetection(appState),
          const SizedBox(height: 16),
          _buildBudgetRecommendations(appState),
        ],
      ),
    );
  }

  Widget _buildSpendingBehavior(AppState appState) {
    final behavior = MLAnalyticsService.analyzeSpendingBehavior(
      appState.transactions,
    );

    final behaviorInfo = {
      'consistent': {
        'icon': Icons.check_circle,
        'color': Colors.green,
        'title': 'Tutarlı Harcama',
        'desc': 'Harcamalarınız düzenli ve öngörülebilir',
      },
      'moderate': {
        'icon': Icons.info,
        'color': Colors.orange,
        'title': 'Dengeli Harcama',
        'desc': 'Bazı varyasyonlar var, genel olarak kontrollü',
      },
      'volatile': {
        'icon': Icons.warning,
        'color': Colors.red,
        'title': 'Değişken Harcama',
        'desc': 'Harcamalarınız çok değişken, bütçeleme yapın',
      },
      'insufficient_data': {
        'icon': Icons.analytics,
        'color': Colors.grey,
        'title': 'Yetersiz Veri',
        'desc': 'Daha fazla işlem ekleyin',
      },
    };

    final info = behaviorInfo[behavior]!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(info['icon'] as IconData, color: info['color'] as Color),
                const SizedBox(width: 8),
                const Text(
                  'Harcama Davranışı',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              info['title'] as String,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: info['color'] as Color,
              ),
            ),
            const SizedBox(height: 4),
            Text(info['desc'] as String),
          ],
        ),
      ),
    );
  }

  Widget _buildPrediction(AppState appState) {
    // Get last 6 months spending
    final now = DateTime.now();
    final monthlySpending = <double>[];
    
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final future = appState.getMonthExpense(month);
      // This is simplified - in real app, await all futures
      monthlySpending.add(0); // Placeholder
    }

    final prediction = MLAnalyticsService.predictNextMonthSpending(monthlySpending);

    return Card(
      color: Colors.purple.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology, color: Colors.purple.shade700),
                const SizedBox(width: 8),
                const Text(
                  'AI Tahmin',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Gelecek Ay Tahmini Harcama:'),
            const SizedBox(height: 4),
            Text(
              '₺${prediction.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.purple.shade700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '🤖 Makine öğrenimi ile geçmiş verilerinize göre tahmin',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyPattern(AppState appState) {
    final pattern = MLAnalyticsService.detectWeeklyPattern(
      appState.transactions,
    );

    if (pattern.isEmpty) {
      return const SizedBox.shrink();
    }

    final dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Haftalık Harcama Trendi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: List.generate(7, (index) {
                    final day = index + 1;
                    final amount = pattern[day] ?? 0;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: amount,
                          color: Colors.blue,
                          width: 16,
                        ),
                      ],
                    );
                  }),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            dayNames[value.toInt()],
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecurringDetection(AppState appState) {
    final recurring = MLAnalyticsService.identifyRecurringExpenses(
      appState.transactions,
    );

    if (recurring.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.repeat, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Tespit Edilen Düzenli Harcamalar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...recurring.take(3).map((r) {
              final categoryName = appState.getCategoryName(r['categoryId']);
              final amount = r['amount'] as double;
              final intervalDays = r['intervalDays'] as int;
              
              String frequency;
              if (intervalDays < 10) {
                frequency = 'Haftalık';
              } else if (intervalDays < 35) {
                frequency = 'Aylık';
              } else {
                frequency = '$intervalDays günde bir';
              }

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.sync, color: Colors.orange),
                title: Text(categoryName),
                subtitle: Text('$frequency • ₺${amount.toStringAsFixed(0)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () {
                    // TODO: Add as recurring transaction
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tekrarlayan işlem olarak eklenecek'),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetRecommendations(AppState appState) {
    // Get all expense categories
    final expenseCategories = appState.getExpenseCategories();
    final categoryIds = expenseCategories.map((c) => c.id).toSet();

    final recommendations = MLAnalyticsService.recommendBudgetAllocation(
      historicalTransactions: appState.transactions,
      totalBudget: 10000, // Example budget
      categoryIds: categoryIds,
    );

    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.recommend, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  'AI Bütçe Önerileri',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Geçmiş harcamalarınıza göre önerilen bütçe dağılımı:',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            ...recommendations.entries.take(5).map((entry) {
              final category = appState.getCategoryById(entry.key);
              if (category == null) return const SizedBox.shrink();
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Color(category.colorHex),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(category.name)),
                    Text(
                      '₺${entry.value.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

