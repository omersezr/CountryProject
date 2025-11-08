import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../services/pdf_service.dart';
import '../../services/csv_service.dart';
import 'package:share_plus/share_plus.dart';
import 'paywall_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final PdfService _pdfService = PdfService();
  final CsvService _csvService = CsvService();
  
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('reports')),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            onSelected: (value) => _handleExport(value, appState),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'pdf',
                enabled: appState.isPremium,
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf),
                    const SizedBox(width: 8),
                    Text(t('export_pdf')),
                    if (!appState.isPremium) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.lock, size: 16),
                    ],
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'csv',
                child: Row(
                  children: [
                    const Icon(Icons.table_chart),
                    const SizedBox(width: 8),
                    Text(t('export_csv')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isExporting
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPeriodSelector(t),
                  const SizedBox(height: 20),
                  _buildSummarySection(appState, t),
                  const SizedBox(height: 20),
                  _buildIncomeExpenseChart(appState, t),
                  const SizedBox(height: 20),
                  _buildCategoryChart(appState, t),
                ],
              ),
            ),
    );
  }

  Widget _buildPeriodSelector(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('period'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDate(context, true),
                    icon: const Icon(Icons.calendar_today),
                    label: Text(DateFormat('dd/MM/yyyy').format(_startDate)),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('—'),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDate(context, false),
                    icon: const Icon(Icons.calendar_today),
                    label: Text(DateFormat('dd/MM/yyyy').format(_endDate)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildQuickPeriodChip(t('this_week'), 7),
                _buildQuickPeriodChip(t('this_month'), 30),
                _buildQuickPeriodChip(t('3_months'), 90),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickPeriodChip(String label, int days) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        setState(() {
          _endDate = DateTime.now();
          _startDate = _endDate.subtract(Duration(days: days));
        });
      },
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Widget _buildSummarySection(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return FutureBuilder<Map<String, double>>(
      future: _calculateSummary(appState),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!;
        final currencyFormatter = NumberFormat.currency(
          symbol: _getCurrencySymbol(appState.settings?.currencyCode ?? 'TRY'),
          decimalDigits: 2,
        );

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSummaryRow(
                  t('total_income'),
                  currencyFormatter.format(data['income']),
                  Colors.green,
                ),
                const Divider(),
                _buildSummaryRow(
                  t('total_expense'),
                  currencyFormatter.format(data['expense']),
                  Colors.red,
                ),
                const Divider(),
                _buildSummaryRow(
                  t('net_balance'),
                  currencyFormatter.format(data['balance']),
                  data['balance']! >= 0 ? Colors.blue : Colors.orange,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseChart(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getMonthlyData(appState),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: Text(t('no_data'))),
            ),
          );
        }

        final data = snapshot.data!;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('income_vs_expense'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 && value.toInt() < data.length) {
                                return Text(
                                  data[value.toInt()]['month'] as String,
                                  style: const TextStyle(fontSize: 10),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: true),
                      lineBarsData: [
                        LineChartBarData(
                          spots: data.asMap().entries.map((e) {
                            return FlSpot(
                              e.key.toDouble(),
                              e.value['income'] as double,
                            );
                          }).toList(),
                          isCurved: true,
                          color: Colors.green,
                          barWidth: 3,
                        ),
                        LineChartBarData(
                          spots: data.asMap().entries.map((e) {
                            return FlSpot(
                              e.key.toDouble(),
                              e.value['expense'] as double,
                            );
                          }).toList(),
                          isCurved: true,
                          color: Colors.red,
                          barWidth: 3,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegendItem(t('income'), Colors.green),
                    const SizedBox(width: 16),
                    _buildLegendItem(t('expense'), Colors.red),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildCategoryChart(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return FutureBuilder<Map<String, double>>(
      future: _getCategoryTotals(appState),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final categoryTotals = snapshot.data!;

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
                const SizedBox(height: 16),
                ...categoryTotals.entries.map((entry) {
                  final category = appState.categories
                      .where((c) => c.name == entry.key)
                      .firstOrNull;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: category != null 
                                ? Color(category.colorHex)
                                : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(entry.key)),
                        Text(
                          entry.value.toStringAsFixed(2),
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
      },
    );
  }

  Future<Map<String, double>> _calculateSummary(AppState appState) async {
    final transactions = appState.transactions.where((tx) {
      return tx.date.isAfter(_startDate) && tx.date.isBefore(_endDate.add(const Duration(days: 1)));
    }).toList();

    double income = 0;
    double expense = 0;

    for (var tx in transactions) {
      if (tx.type == TxType.income) {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
    }

    return {
      'income': income,
      'expense': expense,
      'balance': income - expense,
    };
  }

  Future<List<Map<String, dynamic>>> _getMonthlyData(AppState appState) async {
    final months = <Map<String, dynamic>>[];
    var current = DateTime(_startDate.year, _startDate.month);
    final end = DateTime(_endDate.year, _endDate.month);

    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      final income = await appState.getMonthIncome(current);
      final expense = await appState.getMonthExpense(current);

      months.add({
        'month': DateFormat('MMM').format(current),
        'income': income,
        'expense': expense,
      });

      current = DateTime(current.year, current.month + 1);
    }

    return months;
  }

  Future<Map<String, double>> _getCategoryTotals(AppState appState) async {
    final transactions = appState.transactions.where((tx) {
      return tx.date.isAfter(_startDate) && 
             tx.date.isBefore(_endDate.add(const Duration(days: 1))) &&
             tx.type == TxType.expense;
    }).toList();

    final categoryTotals = <String, double>{};

    for (var tx in transactions) {
      final categoryName = appState.getCategoryName(tx.categoryId);
      categoryTotals[categoryName] = (categoryTotals[categoryName] ?? 0) + tx.amount;
    }

    return categoryTotals;
  }

  Future<void> _handleExport(String type, AppState appState) async {
    if (type == 'pdf' && !appState.isPremium) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const PaywallScreen()),
      );
      return;
    }

    setState(() => _isExporting = true);

    try {
      final transactions = appState.transactions.where((tx) {
        return tx.date.isAfter(_startDate) && 
               tx.date.isBefore(_endDate.add(const Duration(days: 1)));
      }).toList();

      final categories = <int, Category>{};
      for (var tx in transactions) {
        final cat = appState.getCategoryById(tx.categoryId);
        if (cat != null) {
          categories[tx.categoryId] = cat;
        }
      }

      final summary = await _calculateSummary(appState);

      if (type == 'pdf') {
        final pdfFile = await _pdfService.generateTransactionReport(
          transactions: transactions,
          categories: categories,
          title: 'Finansal Rapor',
          startDate: _startDate,
          endDate: _endDate,
          totalIncome: summary['income']!,
          totalExpense: summary['expense']!,
          currencySymbol: _getCurrencySymbol(appState.settings?.currencyCode ?? 'TRY'),
        );

        await _pdfService.sharePdf(pdfFile, 'Finansal Rapor');
      } else {
        final csvFile = await _csvService.exportTransactions(
          transactions: transactions,
          categories: categories,
        );

        await Share.shareXFiles([XFile(csvFile.path)], text: 'Transactions Export');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appState.localizations.t('export_success'))),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${appState.localizations.t('error')}: $e')),
      );
    } finally {
      setState(() => _isExporting = false);
    }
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
}

