import 'dart:math';
import '../data/settings_repository.dart';
import '../models/transaction.dart';
import '../models/goal.dart';

/// AI Service for budget advice and insights
/// TODO: Integrate with OpenAI API or local AI model endpoint
class AiService {
  final SettingsRepository _settingsRepo = SettingsRepository();

  /// Static budget coach method with heuristics-based advice
  /// Free: 5/month; Premium: unlimited -> Counter stored in AppSettings
  static String budgetCoach({
    required double thisWeekDining,
    required double lastWeekDining,
    required double monthlyGoalRemaining,
    required int daysLeftInMonth,
    String locale = 'tr',
  }) {
    final delta = thisWeekDining - lastWeekDining;
    final needPerDay = daysLeftInMonth > 0 ? (monthlyGoalRemaining / daysLeftInMonth) : 0.0;
    
    String t(String tr, String en) => locale == 'tr' ? tr : en;
    
    final advice = <String>[];

    if (delta > 0) {
      advice.add(
        t(
          "Bu hafta dışarıda yemeğe ${thisWeekDining.toStringAsFixed(0)}₺ harcadın, geçen haftadan ${delta.toStringAsFixed(0)}₺ fazla.",
          "You spent ₺${thisWeekDining.toStringAsFixed(0)} on dining this week, ₺${delta.toStringAsFixed(0)} more than last week.",
        ),
      );
    } else {
      advice.add(
        t(
          "Bu hafta dışarıda yemeğe ${thisWeekDining.toStringAsFixed(0)}₺ harcadın, geçen haftaya göre iyi gidiyorsun.",
          "You spent ₺${thisWeekDining.toStringAsFixed(0)} on dining this week — trending better than last week.",
        ),
      );
    }

    if (needPerDay > 0) {
      advice.add(
        t(
          "Ay sonu hedefini yakalamak için günlük yaklaşık ${needPerDay.toStringAsFixed(0)}₺ ayırmalısın.",
          "To hit your end-of-month goal, set aside about ₺${needPerDay.toStringAsFixed(0)} per day.",
        ),
      );
    }

    // Small "cut suggestion"
    final cut = max(0, (thisWeekDining * 0.25)).toStringAsFixed(0);
    advice.add(
      t(
        "Bu hafta dışarıda yemekten ~${cut}₺ azaltabilirsen hedefin için alan açarsın.",
        "If you trim ~₺${cut} from dining this week, you'll create room for your goal.",
      ),
    );

    return advice.join(" ");
  }

  /// Get AI-powered budget advice based on monthly data and goals
  /// TODO: Replace stub with actual API call to OpenAI/local model
  Future<String?> getAiBudgetAdvice({
    required double currentIncome,
    required double currentExpense,
    required Map<String, double> categorySpending,
    List<Goal>? goals,
  }) async {
    // Check if user can use AI
    final canUse = await _settingsRepo.canUseAi();
    if (!canUse) {
      return null;
    }

    // Increment usage counter
    await _settingsRepo.incrementAiUsage();

    // STUB: Generate simple advice based on data
    // TODO: Replace with actual AI API call
    final balance = currentIncome - currentExpense;
    final savingsRate = currentIncome > 0 ? (balance / currentIncome * 100) : 0;

    final suggestions = <String>[];

    if (savingsRate < 20) {
      suggestions.add('💡 Gelirlerinizin en az %20\'sini biriktirmeyi hedefleyin.');
    }

    if (currentExpense > currentIncome) {
      final deficit = currentExpense - currentIncome;
      suggestions.add('⚠️ Bu ay ${deficit.toStringAsFixed(2)} TL açık verdiniz. Harcamalarınızı gözden geçirin.');
    }

    // Find highest spending category
    if (categorySpending.isNotEmpty) {
      final highest = categorySpending.entries.reduce((a, b) => a.value > b.value ? a : b);
      suggestions.add('📊 En çok harcama yaptığınız kategori: ${highest.key} (${highest.value.toStringAsFixed(2)} TL)');
    }

    // Goal-related advice
    if (goals != null && goals.isNotEmpty) {
      for (var goal in goals.where((g) => g.isActive)) {
        final dailyTarget = goal.dailySavingTarget;
        if (dailyTarget != null && dailyTarget > 0) {
          suggestions.add('🎯 "${goal.title}" hedefi için günlük ${dailyTarget.toStringAsFixed(2)} TL biriktirmelisiniz.');
        }
      }
    }

    return suggestions.isEmpty ? null : suggestions.join('\n\n');
  }

  /// Categorize transaction based on note using AI
  /// TODO: Replace stub with actual NLP/AI categorization
  Future<int?> categorizeTransaction(String note) async {
    // STUB: Simple keyword matching
    // TODO: Implement actual AI-based categorization
    
    // This is handled by TransactionRepository.autoCategorize
    // Just a placeholder for future AI enhancement
    return null;
  }

  /// Detect anomalies in transaction patterns
  /// TODO: Enhance with ML-based anomaly detection
  Future<List<String>> detectAnomaly(List<Transaction> transactions) async {
    final canUse = await _settingsRepo.canUseAi();
    if (!canUse) {
      return [];
    }

    await _settingsRepo.incrementAiUsage();

    // STUB: Simple threshold-based detection
    // TODO: Replace with ML model for pattern recognition
    final anomalies = <String>[];

    if (transactions.isEmpty) return anomalies;

    final amounts = transactions.map((t) => t.amount).toList();
    final avgAmount = amounts.reduce((a, b) => a + b) / amounts.length;
    final threshold = avgAmount * 2.5;

    for (var tx in transactions) {
      if (tx.amount > threshold) {
        anomalies.add('Olağandışı yüksek harcama tespit edildi: ${tx.amount.toStringAsFixed(2)} TL');
      }
    }

    return anomalies;
  }

  /// Generate spending insights with AI analysis
  /// TODO: Enhance with actual AI model for deeper insights
  Future<String?> generateSpendingInsights({
    required Map<String, dynamic> monthlyData,
    required Map<String, dynamic> comparisonData,
  }) async {
    final canUse = await _settingsRepo.canUseAi();
    if (!canUse) {
      return null;
    }

    await _settingsRepo.incrementAiUsage();

    // STUB: Generate basic insights
    // TODO: Replace with AI-powered deep analysis
    final insights = <String>[];

    final currentExpense = monthlyData['expense'] as double? ?? 0;
    final previousExpense = comparisonData['expense'] as double? ?? 0;

    if (previousExpense > 0) {
      final change = ((currentExpense - previousExpense) / previousExpense * 100);
      if (change > 10) {
        insights.add('📈 Harcamalarınız geçen aya göre %${change.toStringAsFixed(1)} arttı.');
      } else if (change < -10) {
        insights.add('📉 Harika! Harcamalarınız geçen aya göre %${change.abs().toStringAsFixed(1)} azaldı.');
      }
    }

    return insights.isEmpty ? null : insights.join('\n');
  }

  /// Check remaining AI usage for free users
  Future<int> getRemainingUsage() async {
    final settings = await _settingsRepo.get();
    if (settings.isPremium) return -1; // Unlimited

    final now = DateTime.now();
    final lastReset = settings.lastAiResetDate != null 
        ? DateTime.parse(settings.lastAiResetDate!)
        : null;

    if (lastReset == null || 
        now.month != lastReset.month || 
        now.year != lastReset.year) {
      return 5; // Fresh month
    }

    return (5 - settings.aiUsageCount).clamp(0, 5);
  }
}

