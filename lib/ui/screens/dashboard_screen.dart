import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../models/transaction.dart';
import '../../services/ai_service.dart';
import '../../services/voice_service.dart';
import '../../data/transaction_repository.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/budget_progress_card.dart';
import 'add_transaction_screen.dart';
import 'recurring_transactions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AiService _aiService = AiService();
  final VoiceService _voiceService = VoiceService();
  final TransactionRepository _transactionRepo = TransactionRepository();
  DateTime _selectedMonth = DateTime.now();
  String? _aiInsight;
  bool _isLoadingAi = false;

  @override
  void initState() {
    super.initState();
    _loadMonthData();
  }

  Future<void> _loadMonthData() async {
    final appState = Provider.of<AppState>(context, listen: false);
    await appState.getMonthTransactions(_selectedMonth);
    _loadAiInsights();
  }

  Future<void> _loadAiInsights() async {
    if (_isLoadingAi) return;
    
    setState(() => _isLoadingAi = true);
    
    final appState = Provider.of<AppState>(context, listen: false);
    final income = await appState.getMonthIncome(_selectedMonth);
    final expense = await appState.getMonthExpense(_selectedMonth);
    final categoryTotals = await appState.getMonthCategoryTotals(_selectedMonth);
    
    final categorySpending = <String, double>{};
    for (var entry in categoryTotals.entries) {
      final categoryName = appState.getCategoryName(entry.key);
      categorySpending[categoryName] = entry.value;
    }

    final insight = await _aiService.getAiBudgetAdvice(
      currentIncome: income,
      currentExpense: expense,
      categorySpending: categorySpending,
      goals: appState.getActiveGoals(),
    );

    setState(() {
      _aiInsight = insight;
      _isLoadingAi = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;
    final currencyFormatter = NumberFormat.currency(
      symbol: _getCurrencySymbol(appState.settings?.currencyCode ?? 'TRY'),
      decimalDigits: 2,
    );

    // Count unpaid recurring transactions
    final unpaidCount = appState.transactions.where((tx) => !tx.isPaid && tx.isRecurring).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('dashboard')),
        actions: [
          if (unpaidCount > 0)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.repeat),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const RecurringTransactionsScreen(),
                      ),
                    );
                  },
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unpaidCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.mic),
            onPressed: _startVoiceInput,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadMonthData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMonthSelector(t),
              const SizedBox(height: 20),
              _buildSummaryCards(appState, t, currencyFormatter),
              const SizedBox(height: 20),
              _buildCategoryChart(appState, t),
              const SizedBox(height: 20),
              _buildBudgetProgress(appState, t),
              const SizedBox(height: 20),
              if (_aiInsight != null) _buildAiInsights(t),
              const SizedBox(height: 20),
              _buildRecentTransactions(appState, t, currencyFormatter),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddTransaction(context),
        icon: const Icon(Icons.add),
        label: Text(t('quick_add')),
      ),
    );
  }

  Widget _buildMonthSelector(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                });
                _loadMonthData();
              },
            ),
            Text(
              DateFormat('MMMM yyyy').format(_selectedMonth),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                setState(() {
                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                });
                _loadMonthData();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
    NumberFormat currencyFormatter,
  ) {
    return FutureBuilder<Map<String, double>>(
      future: _loadSummaryData(appState),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!;
        final income = data['income']!;
        final expense = data['expense']!;
        final balance = income - expense;

        return Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                t('income'),
                currencyFormatter.format(income),
                Colors.green,
                Icons.arrow_upward,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                t('expense'),
                currencyFormatter.format(expense),
                Colors.red,
                Icons.arrow_downward,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                t('balance'),
                currencyFormatter.format(balance),
                balance >= 0 ? Colors.blue : Colors.orange,
                Icons.account_balance_wallet,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return FutureBuilder<Map<int, double>>(
      future: appState.getMonthCategoryTotals(_selectedMonth),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: Text(t('no_data'))),
            ),
          );
        }

        final categoryTotals = snapshot.data!;
        final total = categoryTotals.values.fold(0.0, (sum, val) => sum + val);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('expense_by_category'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: categoryTotals.entries.map((entry) {
                        final category = appState.getCategoryById(entry.key);
                        final percentage = (entry.value / total * 100);
                        return PieChartSectionData(
                          value: entry.value,
                          title: '${percentage.toStringAsFixed(0)}%',
                          color: category != null ? Color(category.colorHex) : Colors.grey,
                          radius: 80,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categoryTotals.entries.map((entry) {
                    final category = appState.getCategoryById(entry.key);
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: category != null ? Color(category.colorHex) : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          category?.name ?? 'Unknown',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBudgetProgress(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return FutureBuilder<Map<int, Map<String, double>>>(
      future: appState.getBudgetProgress(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final progress = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('budget_progress'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...progress.entries.map((entry) {
              final category = appState.getCategoryById(entry.key);
              if (category == null) return const SizedBox.shrink();
              
              return BudgetProgressCard(
                category: category,
                spent: entry.value['spent']!,
                limit: entry.value['limit']!,
                percentage: entry.value['percentage']!,
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildAiInsights(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      color: Colors.purple.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: Colors.purple),
                const SizedBox(width: 8),
                Text(
                  t('ai_coach'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(_aiInsight ?? ''),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactions(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
    NumberFormat currencyFormatter,
  ) {
    return FutureBuilder<List<Transaction>>(
      future: appState.getMonthTransactions(_selectedMonth),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final transactions = snapshot.data!.take(10).toList();

        if (transactions.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: Text(t('no_data'))),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('recent_transactions'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  t('quick_add'),
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildQuickAddShortcuts(appState, t),
            const SizedBox(height: 12),
            ...transactions.map((tx) => TransactionListItem(
              transaction: tx,
              category: appState.getCategoryById(tx.categoryId),
              currencyFormatter: currencyFormatter,
              onTap: () => _editTransaction(tx),
            )),
          ],
        );
      },
    );
  }

  Widget _buildQuickAddShortcuts(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return FutureBuilder<List<int>>(
      future: _transactionRepo.getLastUsedCategories(limit: 3),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final categoryIds = snapshot.data!;
        
        return Wrap(
          spacing: 8,
          children: categoryIds.map((categoryId) {
            final category = appState.getCategoryById(categoryId);
            if (category == null) return const SizedBox.shrink();
            
            return ActionChip(
              avatar: CircleAvatar(
                backgroundColor: Color(category.colorHex),
                child: Icon(
                  _getIconData(category.iconName),
                  size: 16,
                  color: Colors.white,
                ),
              ),
              label: Text(category.name),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AddTransactionScreen(
                      voiceData: {'categoryId': categoryId},
                    ),
                  ),
                );
              },
            );
          }).toList(),
        );
      },
    );
  }

  IconData _getIconData(String iconName) {
    final iconMap = {
      'restaurant': Icons.restaurant,
      'directions_car': Icons.directions_car,
      'shopping_cart': Icons.shopping_cart,
      'movie': Icons.movie,
      'receipt': Icons.receipt,
      'local_hospital': Icons.local_hospital,
      'school': Icons.school,
      'more_horiz': Icons.more_horiz,
      'payments': Icons.payments,
      'trending_up': Icons.trending_up,
      'attach_money': Icons.attach_money,
    };
    return iconMap[iconName] ?? Icons.category;
  }

  Future<Map<String, double>> _loadSummaryData(AppState appState) async {
    final income = await appState.getMonthIncome(_selectedMonth);
    final expense = await appState.getMonthExpense(_selectedMonth);
    return {'income': income, 'expense': expense};
  }

  String _getCurrencySymbol(String code) {
    switch (code) {
      case 'USD': return '\$';
      case 'EUR': return '€';
      case 'GBP': return '£';
      case 'TRY':
      default: return '₺';
    }
  }

  Future<void> _startVoiceInput() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final t = appState.localizations.t;
    
    final available = await _voiceService.isAvailable();
    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('error_voice_not_available'))),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('voice_input')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mic, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(t('listening')),
          ],
        ),
      ),
    );

    await _voiceService.startListening(
      onResult: (result) {
        Navigator.of(context).pop();
        _handleVoiceResult(result);
      },
      locale: appState.locale == 'tr' ? 'tr-TR' : 'en-US',
    );
  }

  void _handleVoiceResult(String result) {
    final appState = Provider.of<AppState>(context, listen: false);
    final parsed = _voiceService.parseVoiceInput(result, appState.locale);
    
    if (parsed != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AddTransactionScreen(voiceData: parsed),
        ),
      );
    }
  }

  void _navigateToAddTransaction(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
    );
  }

  void _editTransaction(Transaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(transaction: transaction),
      ),
    );
  }
}

