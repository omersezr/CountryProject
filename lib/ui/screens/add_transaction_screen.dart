import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../models/transaction.dart';
import '../../models/category.dart';

class AddTransactionScreen extends StatefulWidget {
  final Transaction? transaction;
  final Map<String, dynamic>? voiceData;

  const AddTransactionScreen({
    super.key,
    this.transaction,
    this.voiceData,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  TxType _type = TxType.expense;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = false;
  String? _recurringFrequency;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.transaction != null) {
      // Edit mode
      final tx = widget.transaction!;
      _amountController.text = tx.amount.toString();
      _noteController.text = tx.note ?? '';
      _type = tx.type;
      _selectedDate = tx.date;
      _isRecurring = tx.isRecurring;
      _recurringFrequency = tx.recurringFrequency;
      
      // Category will be set in build after categories are loaded
    } else if (widget.voiceData != null) {
      // Voice input mode
      final data = widget.voiceData!;
      _amountController.text = data['amount'].toString();
      _noteController.text = data['note'] ?? '';
      _type = data['isExpense'] ? TxType.expense : TxType.income;
      _selectedDate = data['date'] ?? DateTime.now();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;
    
    final categories = _type == TxType.expense 
        ? appState.getExpenseCategories()
        : appState.getIncomeCategories();

    // Set category if editing
    if (widget.transaction != null && _selectedCategory == null) {
      _selectedCategory = appState.getCategoryById(widget.transaction!.categoryId);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? t('add_transaction') : t('edit_transaction')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type Toggle
            _buildTypeToggle(t),
            const SizedBox(height: 20),

            // Amount Input with Numpad
            _buildAmountInput(t),
            const SizedBox(height: 20),

            // Category Selector
            _buildCategorySelector(categories, t),
            const SizedBox(height: 20),

            // Date Picker
            _buildDatePicker(t),
            const SizedBox(height: 20),

            // Note Input
            _buildNoteInput(t),
            const SizedBox(height: 20),

            // Recurring Toggle
            _buildRecurringToggle(t),
            
            if (_isRecurring) ...[
              const SizedBox(height: 12),
              _buildFrequencySelector(t),
            ],

            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _saveTransaction,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                t('save'),
                style: const TextStyle(fontSize: 18),
              ),
            ),

            if (widget.transaction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _deleteTransaction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  t('delete'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggle(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: SizedBox(
                  width: double.infinity,
                  child: Text(
                    t('expense'),
                    textAlign: TextAlign.center,
                  ),
                ),
                selected: _type == TxType.expense,
                selectedColor: Colors.red.shade100,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _type = TxType.expense;
                      _selectedCategory = null;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChoiceChip(
                label: SizedBox(
                  width: double.infinity,
                  child: Text(
                    t('income'),
                    textAlign: TextAlign.center,
                  ),
                ),
                selected: _type == TxType.income,
                selectedColor: Colors.green.shade100,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _type = TxType.income;
                      _selectedCategory = null;
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountInput(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('amount'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: '0.00',
                border: const OutlineInputBorder(),
                prefixText: _getCurrencySymbol(),
                prefixStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return t('error_invalid_amount');
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return t('error_invalid_amount');
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector(
    List<Category> categories,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('category'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Category>(
              value: _selectedCategory,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: t('select_category'),
              ),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(category.colorHex),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getIconData(category.iconName),
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(category.name),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCategory = value);
              },
              validator: (value) {
                if (value == null) {
                  return t('error_select_category');
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: Text(t('date')),
        subtitle: Text(DateFormat('dd MMM yyyy').format(_selectedDate)),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _selectedDate,
            firstDate: DateTime(2000),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (picked != null) {
            setState(() => _selectedDate = picked);
          }
        },
      ),
    );
  }

  Widget _buildNoteInput(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _noteController,
          decoration: InputDecoration(
            labelText: t('note'),
            hintText: t('add_note'),
            border: const OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
      ),
    );
  }

  Widget _buildRecurringToggle(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: SwitchListTile(
        title: Text(t('is_recurring')),
        subtitle: Text(t('recurring')),
        value: _isRecurring,
        onChanged: (value) {
          setState(() {
            _isRecurring = value;
            if (!value) _recurringFrequency = null;
          });
        },
      ),
    );
  }

  Widget _buildFrequencySelector(String Function(String, {Map<String, dynamic>? params}) t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DropdownButtonFormField<String>(
          value: _recurringFrequency,
          decoration: InputDecoration(
            labelText: t('recurring_frequency'),
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'daily', child: Text(t('daily'))),
            DropdownMenuItem(value: 'weekly', child: Text(t('weekly'))),
            DropdownMenuItem(value: 'monthly', child: Text(t('monthly'))),
            DropdownMenuItem(value: 'yearly', child: Text(t('yearly'))),
          ],
          onChanged: (value) {
            setState(() => _recurringFrequency = value);
          },
        ),
      ),
    );
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final appState = Provider.of<AppState>(context, listen: false);
    final t = appState.localizations.t;

    final amount = double.parse(_amountController.text);
    final note = _noteController.text.isEmpty ? null : _noteController.text;

    try {
      if (widget.transaction == null) {
        // Add new transaction
        final transaction = Transaction(
          amount: amount,
          type: _type,
          categoryId: _selectedCategory!.id,
          date: _selectedDate,
          note: note,
          isRecurring: _isRecurring,
          recurringFrequency: _recurringFrequency,
          nextRecurringDate: _isRecurring ? _calculateNextRecurringDate() : null,
        );
        await appState.addTransaction(transaction);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('transaction_added'))),
        );
      } else {
        // Update existing transaction
        final updated = widget.transaction!.copyWith(
          amount: amount,
          type: _type,
          categoryId: _selectedCategory!.id,
          date: _selectedDate,
          note: note,
          isRecurring: _isRecurring,
          recurringFrequency: _recurringFrequency,
          nextRecurringDate: _isRecurring ? _calculateNextRecurringDate() : null,
        );
        await appState.updateTransaction(updated);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('transaction_updated'))),
        );
      }

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${t('error')}: $e')),
      );
    }
  }

  Future<void> _deleteTransaction() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final t = appState.localizations.t;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('confirm_delete')),
        content: Text(t('confirm_delete_transaction')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(t('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.transaction != null) {
      try {
        await appState.deleteTransaction(widget.transaction!.id);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('transaction_deleted'))),
        );
        
        Navigator.of(context).pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${t('error')}: $e')),
        );
      }
    }
  }

  DateTime? _calculateNextRecurringDate() {
    if (!_isRecurring || _recurringFrequency == null) return null;

    switch (_recurringFrequency) {
      case 'daily':
        return _selectedDate.add(const Duration(days: 1));
      case 'weekly':
        return _selectedDate.add(const Duration(days: 7));
      case 'monthly':
        return DateTime(_selectedDate.year, _selectedDate.month + 1, _selectedDate.day);
      case 'yearly':
        return DateTime(_selectedDate.year + 1, _selectedDate.month, _selectedDate.day);
      default:
        return null;
    }
  }

  String _getCurrencySymbol() {
    final appState = Provider.of<AppState>(context, listen: false);
    switch (appState.settings?.currencyCode) {
      case 'USD': return '\$';
      case 'EUR': return '€';
      case 'GBP': return '£';
      case 'TRY':
      default: return '₺';
    }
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
}

