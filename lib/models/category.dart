import 'package:isar/isar.dart';

part 'category.g.dart';

@collection
class Category {
  Id id = Isar.autoIncrement;

  late String name;

  late int colorHex;

  late String iconName; // Icon code point or name

  late bool isDefault;

  late bool isIncome;

  int? parentId; // For sub-budgets

  double? monthlyLimit;

  Category({
    this.id = Isar.autoIncrement,
    required this.name,
    required this.colorHex,
    required this.iconName,
    this.isDefault = false,
    this.isIncome = false,
    this.parentId,
    this.monthlyLimit,
  });

  Category copyWith({
    Id? id,
    String? name,
    int? colorHex,
    String? iconName,
    bool? isDefault,
    bool? isIncome,
    int? parentId,
    double? monthlyLimit,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      isDefault: isDefault ?? this.isDefault,
      isIncome: isIncome ?? this.isIncome,
      parentId: parentId ?? this.parentId,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    );
  }
}

