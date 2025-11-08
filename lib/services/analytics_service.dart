import '../models/transaction.dart';

/// Analytics service with statistical methods for anomaly detection
class AnalyticsService {
  /// IQR-based anomaly detection for transactions
  /// Returns transactions that are statistical outliers (outside 1.5*IQR range)
  static List<Transaction> detectAnomalies(List<Transaction> txs) {
    if (txs.isEmpty) return [];

    final amounts = txs.map((e) => e.amount).toList()..sort();
    
    final q1 = _percentile(amounts, 0.25);
    final q3 = _percentile(amounts, 0.75);
    final iqr = q3 - q1;
    
    final lower = q1 - 1.5 * iqr;
    final upper = q3 + 1.5 * iqr;

    return txs.where((t) => t.amount < lower || t.amount > upper).toList();
  }

  /// Calculate percentile of sorted list
  static double _percentile(List<double> sorted, double p) {
    if (sorted.isEmpty) return 0;
    
    final idx = (p * (sorted.length - 1));
    final lo = idx.floor();
    final hi = idx.ceil();
    
    if (lo == hi) return sorted[lo];
    
    final frac = idx - lo;
    return sorted[lo] + (sorted[hi] - sorted[lo]) * frac;
  }

  /// Calculate standard deviation
  static double standardDeviation(List<double> values) {
    if (values.isEmpty) return 0;
    
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance = values.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) / values.length;
    
    return variance.isFinite ? variance : 0;
  }

  /// Detect spending trends (increasing/decreasing)
  static String analyzeTrend(List<double> monthlySpending) {
    if (monthlySpending.length < 2) return 'insufficient_data';
    
    int increasing = 0;
    int decreasing = 0;
    
    for (int i = 1; i < monthlySpending.length; i++) {
      if (monthlySpending[i] > monthlySpending[i - 1]) {
        increasing++;
      } else if (monthlySpending[i] < monthlySpending[i - 1]) {
        decreasing++;
      }
    }
    
    if (increasing > decreasing * 1.5) return 'increasing';
    if (decreasing > increasing * 1.5) return 'decreasing';
    return 'stable';
  }
}

