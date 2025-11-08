import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/category.dart';

/// CSV Export/Import Service
class CsvService {
  final dateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');

  /// Export transactions to CSV
  Future<File> exportTransactions({
    required List<Transaction> transactions,
    required Map<int, Category> categories,
  }) async {
    final List<List<dynamic>> rows = [
      // Header
      ['Date', 'Type', 'Category', 'Amount', 'Note', 'Recurring'],
    ];

    // Data rows
    for (var tx in transactions) {
      final category = categories[tx.categoryId];
      rows.add([
        dateFormatter.format(tx.date),
        tx.type == TxType.income ? 'Income' : 'Expense',
        category?.name ?? 'Unknown',
        tx.amount,
        tx.note ?? '',
        tx.isRecurring ? 'Yes' : 'No',
      ]);
    }

    // Convert to CSV
    final csv = const ListToCsvConverter().convert(rows);

    // Save to file
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(csv);

    return file;
  }

  /// Import transactions from CSV
  Future<List<Map<String, dynamic>>> importTransactions(File csvFile) async {
    final csvString = await csvFile.readAsString();
    final List<List<dynamic>> csvTable = const CsvToListConverter().convert(csvString);

    if (csvTable.isEmpty) return [];

    // Skip header row
    final dataRows = csvTable.skip(1);
    final transactions = <Map<String, dynamic>>[];

    for (var row in dataRows) {
      if (row.length < 6) continue;

      try {
        final date = dateFormatter.parse(row[0].toString());
        final type = row[1].toString().toLowerCase() == 'income' 
            ? TxType.income 
            : TxType.expense;
        final categoryName = row[2].toString();
        final amount = double.parse(row[3].toString());
        final note = row[4].toString();
        final isRecurring = row[5].toString().toLowerCase() == 'yes';

        transactions.add({
          'date': date,
          'type': type,
          'categoryName': categoryName,
          'amount': amount,
          'note': note.isEmpty ? null : note,
          'isRecurring': isRecurring,
        });
      } catch (e) {
        print('Error parsing CSV row: $e');
        continue;
      }
    }

    return transactions;
  }
}

