import '../models/transaction.dart';

/// Service for generating spending insights and comparisons
class InsightService {
  /// Calculate month-over-month delta percentage for a specific category
  /// Returns percentage change (positive = increase, negative = decrease)
  static double monthOverMonthDelta({
    required List<Transaction> thisMonth,
    required List<Transaction> lastMonth,
    required int categoryId,
  }) {
    final currentSpending = thisMonth
        .where((t) => t.categoryId == categoryId && t.type == TxType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final previousSpending = lastMonth
        .where((t) => t.categoryId == categoryId && t.type == TxType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    if (previousSpending == 0) {
      return currentSpending > 0 ? 100.0 : 0.0;
    }

    return ((currentSpending - previousSpending) / previousSpending) * 100.0;
  }

  /// Generate insight text for category comparison
  static String generateCategoryInsight({
    required String categoryName,
    required double delta,
    String locale = 'tr',
  }) {
    final absDelta = delta.abs();
    
    if (delta > 10) {
      return locale == 'tr'
          ? '$categoryName kategorisinde geçen aya göre %${absDelta.toStringAsFixed(0)} artış'
          : '$categoryName spending increased by ${absDelta.toStringAsFixed(0)}% vs last month';
    } else if (delta < -10) {
      return locale == 'tr'
          ? '$categoryName kategorisinde geçen aya göre %${absDelta.toStringAsFixed(0)} azalış 👍'
          : '$categoryName spending decreased by ${absDelta.toStringAsFixed(0)}% vs last month 👍';
    } else {
      return locale == 'tr'
          ? '$categoryName kategorisinde stabil harcama'
          : '$categoryName spending is stable';
    }
  }

  /// Calculate weekly average spending
  static double weeklyAverage(List<Transaction> transactions) {
    if (transactions.isEmpty) return 0.0;

    final total = transactions
        .where((t) => t.type == TxType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final oldest = transactions.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);
    final newest = transactions.map((t) => t.date).reduce((a, b) => a.isAfter(b) ? a : b);
    
    final weeks = newest.difference(oldest).inDays / 7;
    
    return weeks > 0 ? total / weeks : total;
  }

  /// Find top spending categories
  static List<Map<String, dynamic>> topCategories({
    required List<Transaction> transactions,
    required Map<int, String> categoryNames,
    int limit = 5,
  }) {
    final categoryTotals = <int, double>{};

    for (var tx in transactions.where((t) => t.type == TxType.expense)) {
      categoryTotals[tx.categoryId] = (categoryTotals[tx.categoryId] ?? 0) + tx.amount;
    }

    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(limit).map((e) => {
      'categoryId': e.key,
      'name': categoryNames[e.key] ?? 'Unknown',
      'spent': e.value,
    }).toList();
  }

  /// Generate budget warning message
  static String? budgetWarning({
    required double spent,
    required double limit,
    required String categoryName,
    String locale = 'tr',
  }) {
    if (limit <= 0) return null;

    final percentage = (spent / limit * 100);

    if (percentage >= 100) {
      return locale == 'tr'
          ? '⚠️ $categoryName bütçesi aşıldı! (${percentage.toStringAsFixed(0)}%)'
          : '⚠️ $categoryName budget exceeded! (${percentage.toStringAsFixed(0)}%)';
    } else if (percentage >= 80) {
      return locale == 'tr'
          ? '⚡ $categoryName bütçesi %${percentage.toStringAsFixed(0)}\'e ulaştı'
          : '⚡ $categoryName budget at ${percentage.toStringAsFixed(0)}%';
    }

    return null;
  }
}

