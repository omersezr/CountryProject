import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../models/goal.dart';
import 'paywall_screen.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;
    final goals = appState.goals;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('goals')),
      ),
      body: goals.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.flag, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(t('no_data')),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: goals.length,
              itemBuilder: (context, index) {
                final goal = goals[index];
                return _GoalCard(
                  goal: goal,
                  onTap: () => _editGoal(context, goal),
                  onAddSavings: () => _addSavings(context, goal),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addGoal(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _addGoal(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    
    if (!appState.isPremium) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const PaywallScreen()),
      );
      return;
    }

    _showGoalDialog(context);
  }

  void _editGoal(BuildContext context, Goal goal) {
    _showGoalDialog(context, goal: goal);
  }

  Future<void> _showGoalDialog(BuildContext context, {Goal? goal}) async {
    final appState = Provider.of<AppState>(context, listen: false);
    final t = appState.localizations.t;
    
    final titleController = TextEditingController(text: goal?.title);
    final targetController = TextEditingController(
      text: goal?.targetAmount.toString() ?? '',
    );
    DateTime? deadline = goal?.deadline;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(goal == null ? t('add_goal') : t('edit_goal')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: t('goal_title'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: targetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: t('target_amount'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t('deadline')),
                subtitle: Text(
                  deadline != null 
                      ? DateFormat('dd MMM yyyy').format(deadline)
                      : t('select_date'),
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: deadline ?? DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) {
                    deadline = picked;
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t('save')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final title = titleController.text;
      final target = double.tryParse(targetController.text) ?? 0;

      if (title.isEmpty || target <= 0) return;

      try {
        if (goal == null) {
          await appState.addGoal(
            Goal(
              title: title,
              targetAmount: target,
              deadline: deadline,
            ),
          );
        } else {
          await appState.updateGoal(
            goal.copyWith(
              title: title,
              targetAmount: target,
              deadline: deadline,
            ),
          );
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              goal == null ? t('goal_added') : t('goal_updated'),
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${t('error')}: $e')),
        );
      }
    }
  }

  Future<void> _addSavings(BuildContext context, Goal goal) async {
    final appState = Provider.of<AppState>(context, listen: false);
    final t = appState.localizations.t;
    
    final amountController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('add_savings')),
        content: TextField(
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: t('amount'),
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t('add')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final amount = double.tryParse(amountController.text) ?? 0;
      if (amount > 0) {
        try {
          await appState.addGoalSavings(goal.id, amount);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t('goal_updated'))),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${t('error')}: $e')),
          );
        }
      }
    }
  }
}

class _GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onTap;
  final VoidCallback onAddSavings;

  const _GoalCard({
    required this.goal,
    required this.onTap,
    required this.onAddSavings,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal.progressPercentage;
    final isCompleted = progress >= 100;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goal.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isCompleted)
                    const Icon(Icons.check_circle, color: Colors.green),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (progress / 100).clamp(0, 1),
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted ? Colors.green : Colors.blue,
                  ),
                  minHeight: 12,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${goal.savedAmount.toStringAsFixed(2)} / ${goal.targetAmount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  Text(
                    '${progress.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isCompleted ? Colors.green : Colors.blue,
                    ),
                  ),
                ],
              ),
              if (goal.deadline != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'Deadline: ${DateFormat('dd MMM yyyy').format(goal.deadline!)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    if (goal.daysRemaining != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '(${goal.daysRemaining} gün kaldı)',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ],
              if (!isCompleted && goal.dailySavingTarget != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lightbulb, size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        'Günlük hedef: ${goal.dailySavingTarget!.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ],
              if (!isCompleted) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onAddSavings,
                    icon: const Icon(Icons.add),
                    label: const Text('Birikim Ekle'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

