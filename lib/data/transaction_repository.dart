import 'package:isar/isar.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import 'isar_service.dart';

class TransactionRepository {
  final IsarService _isarService = IsarService();

  Future<List<Transaction>> getAll() async {
    final db = await _isarService.isar;
    return await db.transactions.where().sortByDateDesc().findAll();
  }

  Future<Transaction?> getById(Id id) async {
    final db = await _isarService.isar;
    return await db.transactions.get(id);
  }

  Future<Id> add(Transaction transaction) async {
    final db = await _isarService.isar;
    return await db.writeTxn(() async {
      return await db.transactions.put(transaction);
    });
  }

  Future<void> update(Transaction transaction) async {
    final db = await _isarService.isar;
    await db.writeTxn(() async {
      await db.transactions.put(transaction);
    });
  }

  Future<void> delete(Id id) async {
    final db = await _isarService.isar;
    await db.writeTxn(() async {
      await db.transactions.delete(id);
    });
  }

  Future<List<Transaction>> listTransactionsByMonth(DateTime month) async {
    final db = await _isarService.isar;
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    return await db.transactions
        .where()
        .filter()
        .dateBetween(startOfMonth, endOfMonth)
        .sortByDateDesc()
        .findAll();
  }

  Future<double> sumByMonth(DateTime month, TxType type) async {
    final transactions = await listTransactionsByMonth(month);
    return transactions
        .where((t) => t.type == type)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Future<Map<int, double>> listByCategoryForMonth(DateTime month) async {
    final transactions = await listTransactionsByMonth(month);
    final Map<int, double> categoryTotals = {};

    for (var tx in transactions) {
      if (tx.type == TxType.expense) {
        categoryTotals[tx.categoryId] = (categoryTotals[tx.categoryId] ?? 0) + tx.amount;
      }
    }

    return categoryTotals;
  }

  Future<List<Transaction>> detectAnomalies({double thresholdMultiplier = 2.0}) async {
    final db = await _isarService.isar;
    final now = DateTime.now();
    final lastMonth = now.subtract(const Duration(days: 30));

    final recentTransactions = await db.transactions
        .where()
        .filter()
        .dateGreaterThan(lastMonth)
        .findAll();

    if (recentTransactions.isEmpty) return [];

    // Calculate average transaction amount
    final avgAmount = recentTransactions.fold(0.0, (sum, t) => sum + t.amount) / recentTransactions.length;
    final threshold = avgAmount * thresholdMultiplier;

    // Return transactions above threshold
    return recentTransactions.where((t) => t.amount > threshold).toList();
  }

  Future<int?> autoCategorize(String note) async {
    // Simple keyword-based categorization
    final db = await _isarService.isar;
    final categories = await db.categorys.where().findAll();
    
    final noteLower = note.toLowerCase();
    
    // Turkish keywords
    if (noteLower.contains('market') || noteLower.contains('yemek') || noteLower.contains('restaurant')) {
      return categories.firstWhere((c) => c.name.contains('Yiyecek')).id;
    } else if (noteLower.contains('otobüs') || noteLower.contains('taksi') || noteLower.contains('benzin')) {
      return categories.firstWhere((c) => c.name.contains('Ulaşım')).id;
    } else if (noteLower.contains('fatura') || noteLower.contains('elektrik') || noteLower.contains('su')) {
      return categories.firstWhere((c) => c.name.contains('Faturalar')).id;
    } else if (noteLower.contains('sinema') || noteLower.contains('eğlence') || noteLower.contains('film')) {
      return categories.firstWhere((c) => c.name.contains('Eğlence')).id;
    }
    
    return null;
  }

  Future<Map<String, dynamic>> generateInsights(DateTime currentMonth, DateTime previousMonth) async {
    final currentTransactions = await listTransactionsByMonth(currentMonth);
    final previousTransactions = await listTransactionsByMonth(previousMonth);
    
    final currentExpense = currentTransactions
        .where((t) => t.type == TxType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    final previousExpense = previousTransactions
        .where((t) => t.type == TxType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    final changePercent = previousExpense > 0 
        ? ((currentExpense - previousExpense) / previousExpense * 100) 
        : 0.0;

    // Category-based insights
    final currentByCategory = await listByCategoryForMonth(currentMonth);
    final previousByCategory = await listByCategoryForMonth(previousMonth);
    
    final List<Map<String, dynamic>> categoryInsights = [];
    final db = await _isarService.isar;
    
    for (var entry in currentByCategory.entries) {
      final categoryId = entry.key;
      final currentAmount = entry.value;
      final previousAmount = previousByCategory[categoryId] ?? 0;
      
      if (previousAmount > 0) {
        final categoryChange = ((currentAmount - previousAmount) / previousAmount * 100);
        if (categoryChange.abs() > 10) { // Only significant changes
          final category = await db.categorys.get(categoryId);
          categoryInsights.add({
            'categoryName': category?.name ?? 'Unknown',
            'change': categoryChange,
            'currentAmount': currentAmount,
          });
        }
      }
    }

    return {
      'totalChangePercent': changePercent,
      'currentExpense': currentExpense,
      'previousExpense': previousExpense,
      'categoryInsights': categoryInsights,
    };
  }

  Future<void> recurringTransactionHandler() async {
    final db = await _isarService.isar;
    final now = DateTime.now();

    final recurringTransactions = await db.transactions
        .where()
        .filter()
        .isRecurringEqualTo(true)
        .findAll();

    for (var tx in recurringTransactions) {
      if (tx.nextRecurringDate != null && now.isAfter(tx.nextRecurringDate!)) {
        // Create new transaction instance
        final newTx = Transaction(
          date: tx.nextRecurringDate!,
          amount: tx.amount,
          type: tx.type,
          categoryId: tx.categoryId,
          note: tx.note,
          isRecurring: false, // Individual instance is not recurring
          isPaid: false, // Mark as unpaid initially
        );

        await db.writeTxn(() async {
          await db.transactions.put(newTx);

          // Update next recurring date
          DateTime? nextDate;
          switch (tx.recurringFrequency) {
            case 'daily':
              nextDate = tx.nextRecurringDate!.add(const Duration(days: 1));
              break;
            case 'weekly':
              nextDate = tx.nextRecurringDate!.add(const Duration(days: 7));
              break;
            case 'monthly':
              nextDate = DateTime(
                tx.nextRecurringDate!.year,
                tx.nextRecurringDate!.month + 1,
                tx.nextRecurringDate!.day,
              );
              break;
            case 'yearly':
              nextDate = DateTime(
                tx.nextRecurringDate!.year + 1,
                tx.nextRecurringDate!.month,
                tx.nextRecurringDate!.day,
              );
              break;
          }

          if (nextDate != null) {
            final updatedTx = tx.copyWith(nextRecurringDate: nextDate);
            await db.transactions.put(updatedTx);
          }
        });
      }
    }
  }

  Future<Map<int, Map<String, double>>> budgetProgressByCategory() async {
    final db = await _isarService.isar;
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    
    final categories = await db.categorys.where().filter().monthlyLimitIsNotNull().findAll();
    final categoryTotals = await listByCategoryForMonth(currentMonth);
    
    final Map<int, Map<String, double>> progress = {};
    
    for (var category in categories) {
      final spent = categoryTotals[category.id] ?? 0;
      final limit = category.monthlyLimit ?? 0;
      final percentage = limit > 0 ? (spent / limit * 100) : 0;
      
      progress[category.id] = {
        'spent': spent,
        'limit': limit,
        'percentage': percentage,
      };
    }
    
    return progress;
  }

  Future<List<Transaction>> getRecentTransactions({int limit = 10}) async {
    final db = await _isarService.isar;
    return await db.transactions
        .where()
        .sortByDateDesc()
        .limit(limit)
        .findAll();
  }

  Future<List<int>> getLastUsedCategories({int limit = 3}) async {
    final recent = await getRecentTransactions(limit: 10);
    final categoryIds = <int>[];
    
    for (var tx in recent) {
      if (!categoryIds.contains(tx.categoryId)) {
        categoryIds.add(tx.categoryId);
        if (categoryIds.length >= limit) break;
      }
    }
    
    return categoryIds;
  }
}

