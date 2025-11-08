import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/goal.dart';
import '../models/app_settings.dart';
import '../data/transaction_repository.dart';
import '../data/category_repository.dart';
import '../data/goal_repository.dart';
import '../data/settings_repository.dart';
import '../services/notification_service.dart';
import '../l10n/strings.dart';

/// Global app state management using Provider
class AppState extends ChangeNotifier {
  // Repositories
  final TransactionRepository _transactionRepo = TransactionRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();
  final GoalRepository _goalRepo = GoalRepository();
  final SettingsRepository _settingsRepo = SettingsRepository();
  final NotificationService _notificationService = NotificationService();

  // State
  List<Transaction> _transactions = [];
  List<Category> _categories = [];
  List<Goal> _goals = [];
  AppSettings? _settings;
  bool _isLoading = false;
  String? _error;

  // Localization
  AppLocalizations? _localizations;

  // Getters
  List<Transaction> get transactions => _transactions;
  List<Category> get categories => _categories;
  List<Goal> get goals => _goals;
  AppSettings? get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isPremium => _settings?.isPremium ?? false;
  String get locale => _settings?.locale ?? 'tr';
  AppLocalizations get localizations => _localizations ?? AppLocalizations('tr');

  // Initialize app state
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadSettings();
      await _loadCategories();
      await _loadTransactions();
      await _loadGoals();
      await _notificationService.initialize();
      await _notificationService.updateFromSettings(_settingsRepo);
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load settings
  Future<void> _loadSettings() async {
    _settings = await _settingsRepo.get();
    _localizations = AppLocalizations(_settings?.locale ?? 'tr');
  }

  // Load transactions
  Future<void> _loadTransactions() async {
    _transactions = await _transactionRepo.getAll();
  }

  // Load categories
  Future<void> _loadCategories() async {
    _categories = await _categoryRepo.getAll();
  }

  // Load goals
  Future<void> _loadGoals() async {
    _goals = await _goalRepo.getAll();
  }

  // Transaction operations
  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _transactionRepo.add(transaction);
      await _loadTransactions();
      
      // Check budget alerts
      await _checkBudgetAlerts(transaction);
      
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await _transactionRepo.update(transaction);
      await _loadTransactions();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await _transactionRepo.delete(id);
      await _loadTransactions();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Category operations
  Future<void> addCategory(Category category) async {
    try {
      await _categoryRepo.add(category);
      await _loadCategories();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _categoryRepo.update(category);
      await _loadCategories();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _categoryRepo.delete(id);
      await _loadCategories();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Goal operations
  Future<void> addGoal(Goal goal) async {
    try {
      await _goalRepo.add(goal);
      await _loadGoals();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateGoal(Goal goal) async {
    try {
      await _goalRepo.update(goal);
      await _loadGoals();
      
      // Check if goal is completed
      if (goal.savedAmount >= goal.targetAmount) {
        await _notificationService.showGoalAchieved(goalTitle: goal.title);
      }
      
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteGoal(int id) async {
    try {
      await _goalRepo.delete(id);
      await _loadGoals();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addGoalSavings(int goalId, double amount) async {
    try {
      await _goalRepo.addSavings(goalId, amount);
      await _loadGoals();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Settings operations
  Future<void> updateSettings(AppSettings settings) async {
    try {
      await _settingsRepo.update(settings);
      await _loadSettings();
      await _notificationService.updateFromSettings(_settingsRepo);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> setLanguage(String locale) async {
    if (_settings != null) {
      final updated = _settings!.copyWith(locale: locale);
      await updateSettings(updated);
    }
  }

  Future<void> setCurrency(String currencyCode) async {
    if (_settings != null) {
      final updated = _settings!.copyWith(currencyCode: currencyCode);
      await updateSettings(updated);
    }
  }

  Future<void> setTheme(String themeMode) async {
    if (_settings != null) {
      final updated = _settings!.copyWith(themeMode: themeMode);
      await updateSettings(updated);
    }
  }

  Future<void> setPremium(bool value) async {
    if (_settings != null) {
      final expiryDate = value ? DateTime.now().add(const Duration(days: 7)) : null;
      await _settingsRepo.setPremium(value, expiryDate: expiryDate);
      await _loadSettings();
      notifyListeners();
    }
  }

  // Budget checking
  Future<void> _checkBudgetAlerts(Transaction transaction) async {
    if (transaction.type != TxType.expense) return;

    final category = _categories.firstWhere(
      (c) => c.id == transaction.categoryId,
      orElse: () => Category(name: '', colorHex: 0, iconName: ''),
    );

    if (category.monthlyLimit == null) return;

    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final categoryTotals = await _transactionRepo.listByCategoryForMonth(currentMonth);
    
    final spent = categoryTotals[category.id] ?? 0;
    final limit = category.monthlyLimit!;
    final percentage = (spent / limit * 100);

    // Show alert if >= 80%
    if (percentage >= 80) {
      final currencySymbol = _getCurrencySymbol();
      await _notificationService.showBudgetAlert(
        categoryName: category.name,
        percentage: percentage,
        currencySymbol: currencySymbol,
      );
    }
  }

  String _getCurrencySymbol() {
    switch (_settings?.currencyCode) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'TRY':
      default:
        return '₺';
    }
  }

  // Helper methods
  List<Category> getExpenseCategories() {
    return _categories.where((c) => !c.isIncome).toList();
  }

  List<Category> getIncomeCategories() {
    return _categories.where((c) => c.isIncome).toList();
  }

  List<Goal> getActiveGoals() {
    return _goals.where((g) => g.isActive).toList();
  }

  Future<List<Transaction>> getMonthTransactions(DateTime month) async {
    return await _transactionRepo.listTransactionsByMonth(month);
  }

  Future<double> getMonthIncome(DateTime month) async {
    return await _transactionRepo.sumByMonth(month, TxType.income);
  }

  Future<double> getMonthExpense(DateTime month) async {
    return await _transactionRepo.sumByMonth(month, TxType.expense);
  }

  Future<Map<int, double>> getMonthCategoryTotals(DateTime month) async {
    return await _transactionRepo.listByCategoryForMonth(month);
  }

  Future<Map<int, Map<String, double>>> getBudgetProgress() async {
    return await _transactionRepo.budgetProgressByCategory();
  }

  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  String getCategoryName(int id) {
    final category = getCategoryById(id);
    return category?.name ?? 'Unknown';
  }

  Color getCategoryColor(int id) {
    final category = getCategoryById(id);
    return category != null ? Color(category.colorHex) : Colors.grey;
  }
}

