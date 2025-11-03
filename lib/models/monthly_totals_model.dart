import '../models/transaction_model.dart';

class MonthlyTotals {
  final String id;
  final String userId;
  final int year;
  final int month;
  final double totalIncome;
  final double totalExpenses;
  final double netAmount; // Ingresos - Gastos
  final Map<TransactionCategory, double> incomeByCategory;
  final Map<TransactionCategory, double> expensesByCategory;
  final int transactionCount;
  final DateTime calculatedAt;
  final DateTime updatedAt;

  MonthlyTotals({
    required this.id,
    required this.userId,
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netAmount,
    required this.incomeByCategory,
    required this.expensesByCategory,
    required this.transactionCount,
    required this.calculatedAt,
    required this.updatedAt,
  });

  // Getters útiles
  String get monthYear => '$month/$year';
  String get monthName {
    const monthNames = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return monthNames[month - 1];
  }

  bool get hasProfit => netAmount > 0;
  double get savingsRate =>
      totalIncome > 0 ? (netAmount / totalIncome) * 100 : 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'year': year,
      'month': month,
      'totalIncome': totalIncome,
      'totalExpenses': totalExpenses,
      'netAmount': netAmount,
      'incomeByCategory': incomeByCategory.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'expensesByCategory': expensesByCategory.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'transactionCount': transactionCount,
      'calculatedAt': calculatedAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MonthlyTotals.fromMap(Map<String, dynamic> map) {
    return MonthlyTotals(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      year: map['year']?.toInt() ?? 0,
      month: map['month']?.toInt() ?? 0,
      totalIncome: map['totalIncome']?.toDouble() ?? 0.0,
      totalExpenses: map['totalExpenses']?.toDouble() ?? 0.0,
      netAmount: map['netAmount']?.toDouble() ?? 0.0,
      incomeByCategory: Map<TransactionCategory, double>.from(
        (map['incomeByCategory'] as Map? ?? {}).map(
          (key, value) => MapEntry(
            TransactionCategory.values.firstWhere(
              (e) => e.name == key,
              orElse: () => TransactionCategory.other,
            ),
            value?.toDouble() ?? 0.0,
          ),
        ),
      ),
      expensesByCategory: Map<TransactionCategory, double>.from(
        (map['expensesByCategory'] as Map? ?? {}).map(
          (key, value) => MapEntry(
            TransactionCategory.values.firstWhere(
              (e) => e.name == key,
              orElse: () => TransactionCategory.other,
            ),
            value?.toDouble() ?? 0.0,
          ),
        ),
      ),
      transactionCount: map['transactionCount']?.toInt() ?? 0,
      calculatedAt: DateTime.parse(
        map['calculatedAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        map['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  // Factory para crear desde lista de transacciones
  factory MonthlyTotals.fromTransactions({
    required String userId,
    required int year,
    required int month,
    required List<TransactionModel> transactions,
  }) {
    double totalIncome = 0.0;
    double totalExpenses = 0.0;
    final incomeByCategory = <TransactionCategory, double>{};
    final expensesByCategory = <TransactionCategory, double>{};

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        totalIncome += transaction.amount;
        incomeByCategory[transaction.category] =
            (incomeByCategory[transaction.category] ?? 0.0) +
            transaction.amount;
      } else {
        totalExpenses += transaction.amount;
        expensesByCategory[transaction.category] =
            (expensesByCategory[transaction.category] ?? 0.0) +
            transaction.amount;
      }
    }

    final netAmount = totalIncome - totalExpenses;

    return MonthlyTotals(
      id: '${userId}_${year}_${month}',
      userId: userId,
      year: year,
      month: month,
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      netAmount: netAmount,
      incomeByCategory: incomeByCategory,
      expensesByCategory: expensesByCategory,
      transactionCount: transactions.length,
      calculatedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Copiar con nuevos valores
  MonthlyTotals copyWith({
    String? id,
    String? userId,
    int? year,
    int? month,
    double? totalIncome,
    double? totalExpenses,
    double? netAmount,
    Map<TransactionCategory, double>? incomeByCategory,
    Map<TransactionCategory, double>? expensesByCategory,
    int? transactionCount,
    DateTime? calculatedAt,
    DateTime? updatedAt,
  }) {
    return MonthlyTotals(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      year: year ?? this.year,
      month: month ?? this.month,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      netAmount: netAmount ?? this.netAmount,
      incomeByCategory: incomeByCategory ?? this.incomeByCategory,
      expensesByCategory: expensesByCategory ?? this.expensesByCategory,
      transactionCount: transactionCount ?? this.transactionCount,
      calculatedAt: calculatedAt ?? this.calculatedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Modelo para acumulados anuales
class YearlyTotals {
  final String userId;
  final int year;
  final List<MonthlyTotals> monthlyData;
  final double totalIncomeYear;
  final double totalExpensesYear;
  final double netAmountYear;
  final double averageMonthlyIncome;
  final double averageMonthlyExpenses;

  YearlyTotals({
    required this.userId,
    required this.year,
    required this.monthlyData,
    required this.totalIncomeYear,
    required this.totalExpensesYear,
    required this.netAmountYear,
    required this.averageMonthlyIncome,
    required this.averageMonthlyExpenses,
  });

  factory YearlyTotals.fromMonthlyData({
    required String userId,
    required int year,
    required List<MonthlyTotals> monthlyData,
  }) {
    double totalIncomeYear = 0.0;
    double totalExpensesYear = 0.0;

    for (final month in monthlyData) {
      totalIncomeYear += month.totalIncome;
      totalExpensesYear += month.totalExpenses;
    }

    final monthCount = monthlyData.isNotEmpty ? monthlyData.length : 1;

    return YearlyTotals(
      userId: userId,
      year: year,
      monthlyData: monthlyData,
      totalIncomeYear: totalIncomeYear,
      totalExpensesYear: totalExpensesYear,
      netAmountYear: totalIncomeYear - totalExpensesYear,
      averageMonthlyIncome: totalIncomeYear / monthCount,
      averageMonthlyExpenses: totalExpensesYear / monthCount,
    );
  }

  MonthlyTotals? getMonthData(int month) {
    try {
      return monthlyData.firstWhere((m) => m.month == month);
    } catch (e) {
      return null;
    }
  }
}
