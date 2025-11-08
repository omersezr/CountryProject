import 'package:isar/isar.dart';

part 'transaction.g.dart';

enum TxType {
  income,
  expense,
}

@collection
class Transaction {
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime date;

  late double amount;

  @Enumerated(EnumType.ordinal)
  late TxType type;

  @Index()
  late int categoryId;

  String? note;

  late bool isRecurring;

  String? recurringFrequency; // 'daily', 'weekly', 'monthly', 'yearly'
  
  DateTime? nextRecurringDate;

  bool isPaid; // For recurring transactions

  Transaction({
    this.id = Isar.autoIncrement,
    required this.date,
    required this.amount,
    required this.type,
    required this.categoryId,
    this.note,
    this.isRecurring = false,
    this.recurringFrequency,
    this.nextRecurringDate,
    this.isPaid = true,
  });

  Transaction copyWith({
    Id? id,
    DateTime? date,
    double? amount,
    TxType? type,
    int? categoryId,
    String? note,
    bool? isRecurring,
    String? recurringFrequency,
    DateTime? nextRecurringDate,
    bool? isPaid,
  }) {
    return Transaction(
      id: id ?? this.id,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringFrequency: recurringFrequency ?? this.recurringFrequency,
      nextRecurringDate: nextRecurringDate ?? this.nextRecurringDate,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}

