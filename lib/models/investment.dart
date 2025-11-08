import 'package:isar/isar.dart';

part 'investment.g.dart';

enum InvestmentType {
  forex,    // Döviz (USD, EUR, etc.)
  gold,     // Altın
  crypto,   // Kripto para
  stock,    // Hisse senedi
  other,    // Diğer
}

@collection
class Investment {
  Id id = Isar.autoIncrement;

  late String name; // "USD", "Bitcoin", "Gram Altın", etc.

  @Enumerated(EnumType.ordinal)
  late InvestmentType type;

  late double quantity; // Miktar (örn: 100 USD, 0.5 BTC)

  late double purchasePrice; // Alış fiyatı (TRY cinsinden)

  late DateTime purchaseDate;

  String? notes;

  late bool isActive; // Aktif mi, satıldı mı?

  Investment({
    this.id = Isar.autoIncrement,
    required this.name,
    required this.type,
    required this.quantity,
    required this.purchasePrice,
    required this.purchaseDate,
    this.notes,
    this.isActive = true,
  });

  Investment copyWith({
    Id? id,
    String? name,
    InvestmentType? type,
    double? quantity,
    double? purchasePrice,
    DateTime? purchaseDate,
    String? notes,
    bool? isActive,
  }) {
    return Investment(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Calculate current value based on current market price
  double currentValue(double currentPrice) {
    return quantity * currentPrice;
  }

  /// Calculate profit/loss
  double profitLoss(double currentPrice) {
    final cost = quantity * purchasePrice;
    final current = currentValue(currentPrice);
    return current - cost;
  }

  /// Calculate profit/loss percentage
  double profitLossPercent(double currentPrice) {
    final cost = quantity * purchasePrice;
    if (cost == 0) return 0;
    return (profitLoss(currentPrice) / cost) * 100;
  }
}

