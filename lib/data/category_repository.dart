import 'package:isar/isar.dart';
import '../models/category.dart';
import 'isar_service.dart';

class CategoryRepository {
  final IsarService _isarService = IsarService();

  Future<List<Category>> getAll() async {
    final db = await _isarService.isar;
    return await db.categorys.where().findAll();
  }

  Future<List<Category>> getExpenseCategories() async {
    final db = await _isarService.isar;
    return await db.categorys
        .where()
        .filter()
        .isIncomeEqualTo(false)
        .findAll();
  }

  Future<List<Category>> getIncomeCategories() async {
    final db = await _isarService.isar;
    return await db.categorys
        .where()
        .filter()
        .isIncomeEqualTo(true)
        .findAll();
  }

  Future<Category?> getById(Id id) async {
    final db = await _isarService.isar;
    return await db.categorys.get(id);
  }

  Future<Id> add(Category category) async {
    final db = await _isarService.isar;
    return await db.writeTxn(() async {
      return await db.categorys.put(category);
    });
  }

  Future<void> update(Category category) async {
    final db = await _isarService.isar;
    await db.writeTxn(() async {
      await db.categorys.put(category);
    });
  }

  Future<void> delete(Id id) async {
    final db = await _isarService.isar;
    final category = await getById(id);
    
    if (category?.isDefault == true) {
      throw Exception('Cannot delete default category');
    }
    
    await db.writeTxn(() async {
      await db.categorys.delete(id);
    });
  }

  Future<List<Category>> getSubCategories(int parentId) async {
    final db = await _isarService.isar;
    return await db.categorys
        .where()
        .filter()
        .parentIdEqualTo(parentId)
        .findAll();
  }

  Future<List<Category>> getTopLevelCategories() async {
    final db = await _isarService.isar;
    return await db.categorys
        .where()
        .filter()
        .parentIdIsNull()
        .findAll();
  }
}

