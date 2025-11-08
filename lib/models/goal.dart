import 'package:isar/isar.dart';

part 'goal.g.dart';

@collection
class Goal {
  Id id = Isar.autoIncrement;

  late String title;

  late double targetAmount;

  late double savedAmount;

  DateTime? deadline;

  late bool isActive;

  DateTime? createdAt;

  Goal({
    this.id = Isar.autoIncrement,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0.0,
    this.deadline,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Goal copyWith({
    Id? id,
    String? title,
    double? targetAmount,
    double? savedAmount,
    DateTime? deadline,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      deadline: deadline ?? this.deadline,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  double get progressPercentage {
    if (targetAmount <= 0) return 0;
    return (savedAmount / targetAmount * 100).clamp(0, 100);
  }

  double get remainingAmount {
    return (targetAmount - savedAmount).clamp(0, double.infinity);
  }

  int? get daysRemaining {
    if (deadline == null) return null;
    return deadline!.difference(DateTime.now()).inDays;
  }

  double? get dailySavingTarget {
    final days = daysRemaining;
    if (days == null || days <= 0) return null;
    return remainingAmount / days;
  }

  double? get weeklySavingTarget {
    final days = daysRemaining;
    if (days == null || days <= 0) return null;
    return remainingAmount / (days / 7);
  }
}

