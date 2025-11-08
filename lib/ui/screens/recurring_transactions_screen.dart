import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../models/transaction.dart';

class RecurringTransactionsScreen extends StatelessWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;
    
    final recurringTransactions = appState.transactions.where((tx) => tx.isRecurring).toList();
    final unpaidTransactions = appState.transactions
        .where((tx) => !tx.isPaid && !tx.isRecurring)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(t('recurring')),
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: '${t('recurring')} (${recurringTransactions.length})'),
                Tab(text: 'Ödenmemiş (${unpaidTransactions.length})'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildRecurringList(recurringTransactions, appState, t),
                  _buildUnpaidList(unpaidTransactions, appState, t),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecurringList(
    List<Transaction> transactions,
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.repeat, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(t('no_data')),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final category = appState.getCategoryById(tx.categoryId);
        
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: category != null 
                  ? Color(category.colorHex).withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              child: Icon(
                Icons.repeat,
                color: category != null ? Color(category.colorHex) : Colors.grey,
              ),
            ),
            title: Text(category?.name ?? 'Unknown'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${tx.amount.toStringAsFixed(2)} ${_getFrequencyText(tx.recurringFrequency, t)}'),
                if (tx.nextRecurringDate != null)
                  Text(
                    'Sonraki: ${DateFormat('dd MMM yyyy').format(tx.nextRecurringDate!)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // Navigate to edit
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnpaidList(
    List<Transaction> transactions,
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            const Text('Tüm ödemeler yapıldı! ✓'),
          ],
        ),
      );
    }

    final currencyFormatter = NumberFormat.currency(
      symbol: _getCurrencySymbol(appState.settings?.currencyCode ?? 'TRY'),
      decimalDigits: 2,
    );

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final category = appState.getCategoryById(tx.categoryId);
        final isOverdue = tx.date.isBefore(DateTime.now().subtract(const Duration(days: 7)));
        
        return Card(
          color: isOverdue ? Colors.red.shade50 : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: category != null 
                  ? Color(category.colorHex).withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              child: Icon(
                Icons.payment,
                color: category != null ? Color(category.colorHex) : Colors.grey,
              ),
            ),
            title: Text(category?.name ?? 'Unknown'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(currencyFormatter.format(tx.amount)),
                Text(
                  DateFormat('dd MMM yyyy').format(tx.date),
                  style: TextStyle(
                    fontSize: 12,
                    color: isOverdue ? Colors.red : Colors.grey,
                  ),
                ),
                if (isOverdue)
                  const Text(
                    '⚠️ Gecikmiş',
                    style: TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            trailing: ElevatedButton.icon(
              onPressed: () => _markAsPaid(context, appState, tx, t),
              icon: const Icon(Icons.check, size: 16),
              label: const Text('Ödendi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getFrequencyText(String? frequency, String Function(String, {Map<String, dynamic>? params}) t) {
    switch (frequency) {
      case 'daily':
        return '/ ${t('daily')}';
      case 'weekly':
        return '/ ${t('weekly')}';
      case 'monthly':
        return '/ ${t('monthly')}';
      case 'yearly':
        return '/ ${t('yearly')}';
      default:
        return '';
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

  Future<void> _markAsPaid(
    BuildContext context,
    AppState appState,
    Transaction transaction,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) async {
    try {
      final updated = transaction.copyWith(isPaid: true);
      await appState.updateTransaction(updated);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Ödeme kaydedildi'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${t('error')}: $e')),
      );
    }
  }
}

