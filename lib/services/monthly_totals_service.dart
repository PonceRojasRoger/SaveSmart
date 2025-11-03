import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/monthly_totals_model.dart';
import '../models/transaction_model.dart';
import 'transaction_service.dart';

class MonthlyTotalsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TransactionService _transactionService = TransactionService();

  // Obtener totales mensuales para un usuario
  Stream<List<MonthlyTotals>> getMonthlyTotalsStream(String userId) {
    return _firestore
        .collection('monthlyTotals')
        .where('userId', isEqualTo: userId)
        .orderBy('year', descending: true)
        .orderBy('month', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final docData = doc.data();
            final data = <String, dynamic>{'id': doc.id};
            data.addAll(docData);
            return MonthlyTotals.fromMap(data);
          }).toList(),
        );
  }

  // Obtener totales mensuales como lista
  Future<List<MonthlyTotals>> getMonthlyTotalsList(
    String userId, {
    int? limitMonths,
  }) async {
    try {
      Query query = _firestore
          .collection('monthlyTotals')
          .where('userId', isEqualTo: userId)
          .orderBy('year', descending: true)
          .orderBy('month', descending: true);

      if (limitMonths != null) {
        query = query.limit(limitMonths);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = <String, dynamic>{'id': doc.id};
        final docData = doc.data() as Map<String, dynamic>?;
        if (docData != null) {
          data.addAll(docData);
        }
        return MonthlyTotals.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error obteniendo totales mensuales: $e');
      return [];
    }
  }

  // Obtener totales para un mes específico
  Future<MonthlyTotals?> getMonthlyTotal(
    String userId,
    int year,
    int month,
  ) async {
    try {
      final doc = await _firestore
          .collection('monthlyTotals')
          .doc('${userId}_${year}_${month}')
          .get();

      if (doc.exists) {
        final data = <String, dynamic>{'id': doc.id};
        data.addAll(doc.data()!);
        return MonthlyTotals.fromMap(data);
      }
      return null;
    } catch (e) {
      print('Error obteniendo total mensual: $e');
      return null;
    }
  }

  // Calcular y guardar totales mensuales
  Future<MonthlyTotals> calculateAndSaveMonthlyTotals(
    String userId,
    int year,
    int month,
  ) async {
    try {
      // Obtener transacciones del mes
      final startOfMonth = DateTime(year, month, 1);
      final endOfMonth = DateTime(year, month + 1, 0);

      // Obtener todas las transacciones y filtrar por fecha
      final allTransactions = await _transactionService.getUserTransactionsList(
        userId,
      );
      final monthTransactions = allTransactions
          .where(
            (transaction) =>
                transaction.date.isAfter(
                  startOfMonth.subtract(const Duration(days: 1)),
                ) &&
                transaction.date.isBefore(
                  endOfMonth.add(const Duration(days: 1)),
                ),
          )
          .toList();

      // Crear totales mensuales
      final monthlyTotal = MonthlyTotals.fromTransactions(
        userId: userId,
        year: year,
        month: month,
        transactions: monthTransactions,
      );

      // Guardar en Firebase
      await _firestore
          .collection('monthlyTotals')
          .doc(monthlyTotal.id)
          .set(monthlyTotal.toMap());

      return monthlyTotal;
    } catch (e) {
      print('Error calculando totales mensuales: $e');
      rethrow;
    }
  }

  // Recalcular totales para los últimos N meses
  Future<void> recalculateRecentMonths(String userId, {int months = 6}) async {
    try {
      final now = DateTime.now();

      for (int i = 0; i < months; i++) {
        final targetDate = DateTime(now.year, now.month - i, 1);
        await calculateAndSaveMonthlyTotals(
          userId,
          targetDate.year,
          targetDate.month,
        );
      }
    } catch (e) {
      print('Error recalculando meses recientes: $e');
    }
  }

  // Calcular todos los totales mensuales basados en transacciones existentes
  Future<void> calculateAllMonthlyTotals(String userId) async {
    try {
      print('🔄 Iniciando cálculo de totales mensuales...');

      // Obtener todas las transacciones del usuario
      final allTransactions = await _transactionService.getUserTransactionsList(
        userId,
      );
      print('📊 Encontradas ${allTransactions.length} transacciones');

      if (allTransactions.isEmpty) {
        print('⚠️ No hay transacciones para calcular totales');
        return;
      }

      // Obtener rango de fechas de las transacciones
      final dates = allTransactions.map((t) => t.date).toList();
      dates.sort();
      final firstDate = dates.first;
      final lastDate = dates.last;

      print(
        '📅 Rango de fechas: ${firstDate.year}/${firstDate.month} a ${lastDate.year}/${lastDate.month}',
      );

      // Calcular totales para cada mes en el rango
      DateTime currentMonth = DateTime(firstDate.year, firstDate.month, 1);
      final endMonth = DateTime(lastDate.year, lastDate.month, 1);
      int monthsProcessed = 0;

      while (currentMonth.isBefore(endMonth) ||
          currentMonth.isAtSameMomentAs(endMonth)) {
        print(
          '📈 Calculando totales para ${currentMonth.year}/${currentMonth.month}...',
        );

        await calculateAndSaveMonthlyTotals(
          userId,
          currentMonth.year,
          currentMonth.month,
        );

        monthsProcessed++;

        // Avanzar al siguiente mes
        if (currentMonth.month == 12) {
          currentMonth = DateTime(currentMonth.year + 1, 1, 1);
        } else {
          currentMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);
        }
      }

      print('✅ Totales calculados: $monthsProcessed meses procesados');
    } catch (e) {
      print('❌ Error calculando todos los totales mensuales: $e');
      rethrow;
    }
  }

  // Obtener totales anuales
  Future<YearlyTotals> getYearlyTotals(String userId, int year) async {
    try {
      final monthlyData = await _firestore
          .collection('monthlyTotals')
          .where('userId', isEqualTo: userId)
          .where('year', isEqualTo: year)
          .orderBy('month')
          .get();

      final monthlyTotals = monthlyData.docs
          .map((doc) => MonthlyTotals.fromMap({...doc.data(), 'id': doc.id}))
          .toList();

      return YearlyTotals.fromMonthlyData(
        userId: userId,
        year: year,
        monthlyData: monthlyTotals,
      );
    } catch (e) {
      print('Error obteniendo totales anuales: $e');
      return YearlyTotals.fromMonthlyData(
        userId: userId,
        year: year,
        monthlyData: [],
      );
    }
  }

  // Actualizar total mensual cuando se agrega/elimina una transacción
  Future<void> updateMonthlyTotalOnTransactionChange(
    String userId,
    DateTime transactionDate,
  ) async {
    try {
      await calculateAndSaveMonthlyTotals(
        userId,
        transactionDate.year,
        transactionDate.month,
      );
    } catch (e) {
      print('Error actualizando total mensual: $e');
    }
  }

  // Obtener estadísticas de comparación mensual
  Future<Map<String, dynamic>> getMonthlyComparison(
    String userId,
    int currentYear,
    int currentMonth,
  ) async {
    try {
      final currentTotal = await getMonthlyTotal(
        userId,
        currentYear,
        currentMonth,
      );

      // Mes anterior
      final previousMonth = currentMonth == 1 ? 12 : currentMonth - 1;
      final previousYear = currentMonth == 1 ? currentYear - 1 : currentYear;
      final previousTotal = await getMonthlyTotal(
        userId,
        previousYear,
        previousMonth,
      );

      // Mismo mes del año anterior
      final lastYearTotal = await getMonthlyTotal(
        userId,
        currentYear - 1,
        currentMonth,
      );

      return {
        'current': currentTotal,
        'previous': previousTotal,
        'lastYear': lastYearTotal,
        'incomeChange': _calculatePercentageChange(
          previousTotal?.totalIncome ?? 0,
          currentTotal?.totalIncome ?? 0,
        ),
        'expenseChange': _calculatePercentageChange(
          previousTotal?.totalExpenses ?? 0,
          currentTotal?.totalExpenses ?? 0,
        ),
        'yearOverYearIncomeChange': _calculatePercentageChange(
          lastYearTotal?.totalIncome ?? 0,
          currentTotal?.totalIncome ?? 0,
        ),
        'yearOverYearExpenseChange': _calculatePercentageChange(
          lastYearTotal?.totalExpenses ?? 0,
          currentTotal?.totalExpenses ?? 0,
        ),
      };
    } catch (e) {
      print('Error obteniendo comparación mensual: $e');
      return {};
    }
  }

  // Obtener top categorías de gasto
  Future<List<Map<String, dynamic>>> getTopExpenseCategories(
    String userId, {
    int months = 3,
  }) async {
    try {
      final recentTotals = await getMonthlyTotalsList(
        userId,
        limitMonths: months,
      );
      final categoryTotals = <TransactionCategory, double>{};

      for (final monthTotal in recentTotals) {
        monthTotal.expensesByCategory.forEach((category, amount) {
          categoryTotals[category] = (categoryTotals[category] ?? 0.0) + amount;
        });
      }

      final sortedCategories = categoryTotals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sortedCategories
          .map(
            (entry) => {
              'category': entry.key,
              'amount': entry.value,
              'categoryName': _getCategoryName(entry.key),
            },
          )
          .toList();
    } catch (e) {
      print('Error obteniendo top categorías: $e');
      return [];
    }
  }

  // Funciones auxiliares
  double _calculatePercentageChange(double oldValue, double newValue) {
    if (oldValue == 0) return newValue > 0 ? 100.0 : 0.0;
    return ((newValue - oldValue) / oldValue) * 100;
  }

  // Método para crear datos de ejemplo si el usuario no tiene transacciones
  Future<void> createSampleDataIfEmpty(String userId) async {
    try {
      final existingTransactions = await _transactionService
          .getUserTransactionsList(userId);

      if (existingTransactions.isNotEmpty) {
        print('Ya existen transacciones, no se crearán datos de ejemplo');
        return;
      }

      print('Creando datos de ejemplo para el usuario $userId');

      final now = DateTime.now();
      final sampleTransactions = <TransactionModel>[];

      // Crear transacciones para los últimos 3 meses (reducido para mayor velocidad)
      for (int monthOffset = 0; monthOffset < 3; monthOffset++) {
        final targetDate = DateTime(now.year, now.month - monthOffset, 1);

        // Ingreso mensual principal
        sampleTransactions.add(
          TransactionModel(
            id: 'sample_income_${targetDate.year}_${targetDate.month}',
            userId: userId,
            amount: 4500 + (monthOffset * 200),
            description: 'Salario mensual',
            category: TransactionCategory.salary,
            type: TransactionType.income,
            date: DateTime(targetDate.year, targetDate.month, 5),
            createdAt: DateTime.now(),
          ),
        );

        // Solo gastos principales (reducido de 10 a 5 por mes)
        final expenses = [
          {
            'amount': 1200.0,
            'desc': 'Supermercado y comida',
            'category': TransactionCategory.food,
            'day': 10,
          },
          {
            'amount': 300.0,
            'desc': 'Transporte',
            'category': TransactionCategory.transport,
            'day': 15,
          },
          {
            'amount': 550.0,
            'desc': 'Servicios (luz/agua)',
            'category': TransactionCategory.utilities,
            'day': 8,
          },
          {
            'amount': 800.0,
            'desc': 'Gastos varios',
            'category': TransactionCategory.other,
            'day': 20,
          },
          {
            'amount': 400.0,
            'desc': 'Otros gastos',
            'category': TransactionCategory.other,
            'day': 25,
          },
        ];

        for (final expense in expenses) {
          sampleTransactions.add(
            TransactionModel(
              id: 'sample_expense_${targetDate.year}_${targetDate.month}_${expense['day']}',
              userId: userId,
              amount:
                  (expense['amount'] as double) * (0.9 + (monthOffset * 0.05)),
              description: expense['desc'] as String,
              category: expense['category'] as TransactionCategory,
              type: TransactionType.expense,
              date: DateTime(
                targetDate.year,
                targetDate.month,
                expense['day'] as int,
              ),
              createdAt: DateTime.now(),
            ),
          );
        }
      }

      // Guardar todas las transacciones con progreso
      print(
        'Guardando ${sampleTransactions.length} transacciones de ejemplo...',
      );

      for (int i = 0; i < sampleTransactions.length; i++) {
        await _transactionService.addTransaction(sampleTransactions[i]);
        if ((i + 1) % 5 == 0) {
          print(
            'Progreso: ${i + 1}/${sampleTransactions.length} transacciones guardadas',
          );
        }
      }

      print(
        '✅ Se crearon ${sampleTransactions.length} transacciones de ejemplo exitosamente',
      );
    } catch (e) {
      print('Error creando datos de ejemplo: $e');
    }
  }

  String _getCategoryName(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.salary:
        return 'Salario';
      case TransactionCategory.food:
        return 'Comida';
      case TransactionCategory.transport:
        return 'Transporte';
      case TransactionCategory.utilities:
        return 'Servicios';
      case TransactionCategory.other:
        return 'Otros';
    }
  }

  // Eliminar totales mensuales (para testing o limpieza)
  Future<void> deleteMonthlyTotal(String userId, int year, int month) async {
    try {
      await _firestore
          .collection('monthlyTotals')
          .doc('${userId}_${year}_${month}')
          .delete();
    } catch (e) {
      print('Error eliminando total mensual: $e');
    }
  }

  // Verificar si necesita recálculo
  Future<bool> needsRecalculation(String userId, int year, int month) async {
    try {
      final monthlyTotal = await getMonthlyTotal(userId, year, month);
      if (monthlyTotal == null) return true;

      // Verificar si la fecha de actualización es muy antigua
      final daysSinceUpdate = DateTime.now()
          .difference(monthlyTotal.updatedAt)
          .inDays;
      return daysSinceUpdate > 1; // Recalcular si tiene más de 1 día
    } catch (e) {
      return true;
    }
  }
}
