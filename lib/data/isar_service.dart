import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/goal.dart';
import '../models/app_settings.dart';

class IsarService {
  static final IsarService _instance = IsarService._internal();
  factory IsarService() => _instance;
  IsarService._internal();

  Isar? _isar;

  Future<Isar> get isar async {
    if (_isar != null && _isar!.isOpen) return _isar!;
    _isar = await _initIsar();
    return _isar!;
  }

  Future<Isar> _initIsar() async {
    final dir = await getApplicationDocumentsDirectory();
    return await Isar.open(
      [
        TransactionSchema,
        CategorySchema,
        GoalSchema,
        AppSettingsSchema,
      ],
      directory: dir.path,
      inspector: true,
    );
  }

  Future<void> close() async {
    if (_isar != null && _isar!.isOpen) {
      await _isar!.close();
      _isar = null;
    }
  }

  Future<void> initializeDefaultData() async {
    final db = await isar;
    final categoryCount = await db.categorys.count();
    
    if (categoryCount == 0) {
      await _createDefaultCategories(db);
    }

    final settings = await db.appSettings.get(1);
    if (settings == null) {
      await db.writeTxn(() async {
        await db.appSettings.put(AppSettings());
      });
    }
  }

  Future<void> _createDefaultCategories(Isar db) async {
    final defaultCategories = [
      // Expense Categories
      Category(name: 'Yiyecek & İçecek', colorHex: 0xFFFF5252, iconName: 'restaurant', isDefault: true, isIncome: false),
      Category(name: 'Ulaşım', colorHex: 0xFF2196F3, iconName: 'directions_car', isDefault: true, isIncome: false),
      Category(name: 'Alışveriş', colorHex: 0xFF9C27B0, iconName: 'shopping_cart', isDefault: true, isIncome: false),
      Category(name: 'Eğlence', colorHex: 0xFFFF9800, iconName: 'movie', isDefault: true, isIncome: false),
      Category(name: 'Faturalar', colorHex: 0xFFF44336, iconName: 'receipt', isDefault: true, isIncome: false),
      Category(name: 'Sağlık', colorHex: 0xFF4CAF50, iconName: 'local_hospital', isDefault: true, isIncome: false),
      Category(name: 'Eğitim', colorHex: 0xFF3F51B5, iconName: 'school', isDefault: true, isIncome: false),
      Category(name: 'Diğer Giderler', colorHex: 0xFF9E9E9E, iconName: 'more_horiz', isDefault: true, isIncome: false),
      
      // Income Categories
      Category(name: 'Maaş', colorHex: 0xFF4CAF50, iconName: 'payments', isDefault: true, isIncome: true),
      Category(name: 'Yatırım', colorHex: 0xFF00BCD4, iconName: 'trending_up', isDefault: true, isIncome: true),
      Category(name: 'Diğer Gelirler', colorHex: 0xFF8BC34A, iconName: 'attach_money', isDefault: true, isIncome: true),
    ];

    await db.writeTxn(() async {
      await db.categorys.putAll(defaultCategories);
    });
  }
}

