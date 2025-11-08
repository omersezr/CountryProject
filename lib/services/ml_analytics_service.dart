import 'dart:math';
import '../models/transaction.dart';

/// Machine Learning-based Analytics Service
/// Uses simple statistical methods for pattern recognition
/// TODO: Integrate with TensorFlow Lite for advanced ML
class MLAnalyticsService {
  /// Predict next month's spending based on historical data
  static double predictNextMonthSpending(List<double> monthlySpending) {
    if (monthlySpending.isEmpty) return 0;
    if (monthlySpending.length == 1) return monthlySpending[0];

    // Simple moving average with trend adjustment
    final recentAvg = monthlySpending.length >= 3
        ? (monthlySpending[monthlySpending.length - 1] +
           monthlySpending[monthlySpending.length - 2] +
           monthlySpending[monthlySpending.length - 3]) / 3
        : monthlySpending.reduce((a, b) => a + b) / monthlySpending.length;

    // Calculate trend (linear regression slope)
    final trend = _calculateTrend(monthlySpending);

    return recentAvg + trend;
  }

  /// Detect spending patterns (weekly cycles)
  static Map<int, double> detectWeeklyPattern(List<Transaction> transactions) {
    if (transactions.isEmpty) return {};

    // Group by day of week (1-7, Monday-Sunday)
    final weekdayTotals = <int, double>{};
    final weekdayCounts = <int, int>{};

    for (var tx in transactions.where((t) => t.type == TxType.expense)) {
      final weekday = tx.date.weekday;
      weekdayTotals[weekday] = (weekdayTotals[weekday] ?? 0) + tx.amount;
      weekdayCounts[weekday] = (weekdayCounts[weekday] ?? 0) + 1;
    }

    // Calculate average per weekday
    final weekdayAverages = <int, double>{};
    for (var day in weekdayTotals.keys) {
      weekdayAverages[day] = weekdayTotals[day]! / weekdayCounts[day]!;
    }

    return weekdayAverages;
  }

  /// Identify recurring expenses automatically
  static List<Map<String, dynamic>> identifyRecurringExpenses(
    List<Transaction> transactions,
  ) {
    if (transactions.length < 10) return [];

    // Group by similar amounts and categories
    final patterns = <String, List<Transaction>>{};

    for (var tx in transactions.where((t) => t.type == TxType.expense)) {
      // Round amount to nearest 10 for grouping
      final roundedAmount = (tx.amount / 10).round() * 10;
      final key = '${tx.categoryId}_$roundedAmount';
      
      patterns[key] = patterns[key] ?? [];
      patterns[key]!.add(tx);
    }

    final recurring = <Map<String, dynamic>>[];

    // Analyze patterns
    for (var entry in patterns.entries) {
      final txs = entry.value;
      if (txs.length < 3) continue; // Need at least 3 occurrences

      // Calculate average interval in days
      txs.sort((a, b) => a.date.compareTo(b.date));
      final intervals = <int>[];
      
      for (int i = 1; i < txs.length; i++) {
        intervals.add(txs[i].date.difference(txs[i - 1].date).inDays);
      }

      final avgInterval = intervals.reduce((a, b) => a + b) / intervals.length;
      final stdDev = _standardDeviation(intervals.map((i) => i.toDouble()).toList());

      // If interval is consistent (low std dev), likely recurring
      if (stdDev < avgInterval * 0.3) {
        recurring.add({
          'categoryId': txs.first.categoryId,
          'amount': txs.map((t) => t.amount).reduce((a, b) => a + b) / txs.length,
          'intervalDays': avgInterval.round(),
          'confidence': min(1.0, txs.length / 6), // Max confidence at 6 occurrences
          'sample': txs.first,
        });
      }
    }

    return recurring;
  }

  /// Categorize spending behavior
  static String analyzeSpendingBehavior(List<Transaction> transactions) {
    if (transactions.isEmpty) return 'insufficient_data';

    final expenses = transactions.where((t) => t.type == TxType.expense).toList();
    if (expenses.length < 5) return 'insufficient_data';

    final amounts = expenses.map((t) => t.amount).toList()..sort();
    final median = _percentile(amounts, 0.5);
    final q75 = _percentile(amounts, 0.75);
    final q25 = _percentile(amounts, 0.25);

    // Calculate coefficient of variation
    final mean = amounts.reduce((a, b) => a + b) / amounts.length;
    final stdDev = _standardDeviation(amounts);
    final cv = stdDev / mean;

    if (cv < 0.5) {
      return 'consistent'; // Regular, predictable spending
    } else if (cv < 1.0) {
      return 'moderate'; // Some variation, mostly controlled
    } else {
      return 'volatile'; // High variation, impulsive spending
    }
  }

  /// Recommend budget allocation based on historical data
  static Map<int, double> recommendBudgetAllocation({
    required List<Transaction> historicalTransactions,
    required double totalBudget,
    required Set<int> categoryIds,
  }) {
    if (historicalTransactions.isEmpty || totalBudget <= 0) {
      // Equal distribution if no data
      final perCategory = totalBudget / categoryIds.length;
      return Map.fromEntries(categoryIds.map((id) => MapEntry(id, perCategory)));
    }

    // Calculate historical spending per category
    final categorySpending = <int, double>{};
    for (var tx in historicalTransactions.where((t) => t.type == TxType.expense)) {
      categorySpending[tx.categoryId] = (categorySpending[tx.categoryId] ?? 0) + tx.amount;
    }

    // Calculate proportions
    final total = categorySpending.values.fold(0.0, (a, b) => a + b);
    final recommendations = <int, double>{};

    for (var categoryId in categoryIds) {
      final historicalAmount = categorySpending[categoryId] ?? 0;
      final proportion = total > 0 ? historicalAmount / total : 1.0 / categoryIds.length;
      recommendations[categoryId] = totalBudget * proportion;
    }

    return recommendations;
  }

  /// Calculate linear trend
  static double _calculateTrend(List<double> values) {
    if (values.length < 2) return 0;

    final n = values.length;
    final x = List.generate(n, (i) => i.toDouble());
    
    final xMean = x.reduce((a, b) => a + b) / n;
    final yMean = values.reduce((a, b) => a + b) / n;

    double numerator = 0;
    double denominator = 0;

    for (int i = 0; i < n; i++) {
      numerator += (x[i] - xMean) * (values[i] - yMean);
      denominator += (x[i] - xMean) * (x[i] - xMean);
    }

    return denominator != 0 ? numerator / denominator : 0;
  }

  /// Calculate standard deviation
  static double _standardDeviation(List<double> values) {
    if (values.isEmpty) return 0;
    
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance = values
        .map((x) => pow(x - mean, 2))
        .reduce((a, b) => a + b) / values.length;
    
    return sqrt(variance);
  }

  /// Calculate percentile
  static double _percentile(List<double> sorted, double p) {
    if (sorted.isEmpty) return 0;
    
    final idx = p * (sorted.length - 1);
    final lo = idx.floor();
    final hi = idx.ceil();
    
    if (lo == hi) return sorted[lo];
    
    final frac = idx - lo;
    return sorted[lo] + (sorted[hi] - sorted[lo]) * frac;
  }
}

