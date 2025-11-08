import 'package:flutter/material.dart';

/// Simple budget progress bar with color-coded thresholds
/// Green: < 80%, Yellow: 80-99%, Red: >= 100%
class BudgetBar extends StatelessWidget {
  final double spent;
  final double limit;
  final double height;

  const BudgetBar({
    super.key,
    required this.spent,
    required this.limit,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    if (limit <= 0) return const SizedBox.shrink();

    final ratio = (spent / limit).clamp(0.0, 1.0);
    
    Color color = Colors.green;
    if (ratio >= 1.0) {
      color = Colors.red;
    } else if (ratio >= 0.8) {
      color = Colors.amber;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: ratio,
        minHeight: height,
        color: color,
        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      ),
    );
  }
}

/// Budget bar with label and percentage
class LabeledBudgetBar extends StatelessWidget {
  final String label;
  final double spent;
  final double limit;
  final String currencySymbol;

  const LabeledBudgetBar({
    super.key,
    required this.label,
    required this.spent,
    required this.limit,
    this.currencySymbol = '₺',
  });

  @override
  Widget build(BuildContext context) {
    final percentage = limit > 0 ? (spent / limit * 100) : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${spent.toStringAsFixed(0)} / ${limit.toStringAsFixed(0)} $currencySymbol',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        BudgetBar(spent: spent, limit: limit),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${percentage.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _getPercentageColor(percentage),
              ),
            ),
            if (percentage >= 80)
              Text(
                percentage >= 100 ? 'Aşıldı!' : 'Dikkat!',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _getPercentageColor(percentage),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Color _getPercentageColor(double percentage) {
    if (percentage >= 100) return Colors.red;
    if (percentage >= 80) return Colors.amber.shade700;
    return Colors.green;
  }
}

