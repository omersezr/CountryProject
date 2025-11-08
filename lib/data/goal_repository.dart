import 'package:isar/isar.dart';
import '../models/goal.dart';
import 'isar_service.dart';

class GoalRepository {
  final IsarService _isarService = IsarService();

  Future<List<Goal>> getAll() async {
    final db = await _isarService.isar;
    return await db.goals.where().findAll();
  }

  Future<List<Goal>> getActiveGoals() async {
    final db = await _isarService.isar;
    return await db.goals
        .where()
        .filter()
        .isActiveEqualTo(true)
        .findAll();
  }

  Future<Goal?> getById(Id id) async {
    final db = await _isarService.isar;
    return await db.goals.get(id);
  }

  Future<Id> add(Goal goal) async {
    final db = await _isarService.isar;
    return await db.writeTxn(() async {
      return await db.goals.put(goal);
    });
  }

  Future<void> update(Goal goal) async {
    final db = await _isarService.isar;
    await db.writeTxn(() async {
      await db.goals.put(goal);
    });
  }

  Future<void> delete(Id id) async {
    final db = await _isarService.isar;
    await db.writeTxn(() async {
      await db.goals.delete(id);
    });
  }

  Future<void> addSavings(Id goalId, double amount) async {
    final goal = await getById(goalId);
    if (goal != null) {
      final updated = goal.copyWith(
        savedAmount: goal.savedAmount + amount,
      );
      await update(updated);
    }
  }

  Future<void> toggleActive(Id goalId) async {
    final goal = await getById(goalId);
    if (goal != null) {
      final updated = goal.copyWith(isActive: !goal.isActive);
      await update(updated);
    }
  }
}

