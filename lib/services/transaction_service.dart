import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import 'dart:async';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener transacciones del usuario
  Stream<List<TransactionModel>> getUserTransactions(String userId) {
    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    TransactionModel.fromMap({...doc.data(), 'id': doc.id}),
              )
              .toList(),
        );
  }

  // Obtener transacciones como lista (para análisis de IA)
  Future<List<TransactionModel>> getUserTransactionsList(String userId) async {
    try {
      print('🔍 Buscando transacciones para userId: $userId');

      // Intentar sin orderBy primero para evitar problemas con índices
      final snapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .get();

      print('✅ Documentos encontrados: ${snapshot.docs.length}');

      final transactions = <TransactionModel>[];

      for (var doc in snapshot.docs) {
        try {
          final data = doc.data();
          print('📄 Procesando documento: ${doc.id}');
          print('   Datos: $data');

          // Convertir datos con manejo robusto de fechas
          final transactionData = {...data, 'id': doc.id};

          // Manejar fecha si es Timestamp de Firestore
          if (transactionData['date'] is Timestamp) {
            final timestamp = transactionData['date'] as Timestamp;
            transactionData['date'] = timestamp.toDate().toIso8601String();
            print(
              '   📅 Fecha convertida de Timestamp: ${transactionData['date']}',
            );
          } else if (transactionData['date'] is DateTime) {
            transactionData['date'] = (transactionData['date'] as DateTime)
                .toIso8601String();
            print(
              '   📅 Fecha convertida de DateTime: ${transactionData['date']}',
            );
          }

          // Manejar createdAt si es Timestamp
          if (transactionData['createdAt'] is Timestamp) {
            final timestamp = transactionData['createdAt'] as Timestamp;
            transactionData['createdAt'] = timestamp.toDate().toIso8601String();
          } else if (transactionData['createdAt'] is DateTime) {
            transactionData['createdAt'] =
                (transactionData['createdAt'] as DateTime).toIso8601String();
          }

          final transaction = TransactionModel.fromMap(transactionData);
          print(
            '   ✅ Transacción parseada: ${transaction.description} - ${transaction.amount} - ${transaction.type} - ${transaction.date}',
          );
          transactions.add(transaction);
        } catch (e, stackTrace) {
          print('❌ Error procesando documento ${doc.id}: $e');
          print('   Stack trace: $stackTrace');
        }
      }

      // Ordenar por fecha manualmente (descendente)
      transactions.sort((a, b) => b.date.compareTo(a.date));

      print('✅ Total transacciones cargadas: ${transactions.length}');
      return transactions;
    } catch (e, stackTrace) {
      print('❌ Error en getUserTransactionsList: $e');
      print('   Stack trace: $stackTrace');
      return [];
    }
  }

  // Obtener transacciones por mes
  Stream<List<TransactionModel>> getTransactionsByMonth(
    String userId,
    DateTime month,
  ) {
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0);

    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final allTransactions = snapshot.docs
              .map(
                (doc) =>
                    TransactionModel.fromMap({...doc.data(), 'id': doc.id}),
              )
              .toList();

          // Filtrar por mes en el código para evitar índices complejos
          return allTransactions
              .where(
                (transaction) =>
                    transaction.date.isAfter(
                      startOfMonth.subtract(const Duration(days: 1)),
                    ) &&
                    transaction.date.isBefore(
                      endOfMonth.add(const Duration(days: 1)),
                    ),
              )
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
        });
  }

  // Agregar nueva transacción
  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      await _firestore
          .collection('transactions')
          .doc(transaction.id)
          .set(transaction.toMap());
    } catch (e) {
      throw Exception('Error al agregar transacción: $e');
    }
  }

  // Actualizar transacción
  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await _firestore
          .collection('transactions')
          .doc(transaction.id)
          .update(transaction.toMap());
    } catch (e) {
      throw Exception('Error al actualizar transacción: $e');
    }
  }

  // Eliminar transacción
  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _firestore.collection('transactions').doc(transactionId).delete();
    } catch (e) {
      throw Exception('Error al eliminar transacción: $e');
    }
  }

  // Obtener resumen financiero del mes
  Future<Map<String, double>> getMonthlySummary(
    String userId,
    DateTime month,
  ) async {
    try {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth = DateTime(month.year, month.month + 1, 0);

      final snapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .get();

      double totalIncome = 0;
      double totalExpense = 0;

      for (var doc in snapshot.docs) {
        final transaction = TransactionModel.fromMap({
          ...doc.data(),
          'id': doc.id,
        });
        // Filtrar por mes en el código
        if (transaction.date.isAfter(
              startOfMonth.subtract(const Duration(days: 1)),
            ) &&
            transaction.date.isBefore(
              endOfMonth.add(const Duration(days: 1)),
            )) {
          if (transaction.type == TransactionType.income) {
            totalIncome += transaction.amount;
          } else {
            totalExpense += transaction.amount;
          }
        }
      }

      return {
        'income': totalIncome,
        'expense': totalExpense,
        'balance': totalIncome - totalExpense,
      };
    } catch (e) {
      print('Error en getMonthlySummary: $e');
      return {'income': 0.0, 'expense': 0.0, 'balance': 0.0};
    }
  }

  // Obtener gastos por categoría
  Future<Map<String, double>> getExpensesByCategory(
    String userId,
    DateTime month,
  ) async {
    try {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth = DateTime(month.year, month.month + 1, 0);

      final snapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .get();

      Map<String, double> categoryTotals = {};

      for (var doc in snapshot.docs) {
        final transaction = TransactionModel.fromMap({
          ...doc.data(),
          'id': doc.id,
        });
        // Filtrar por mes y tipo en el código
        if (transaction.date.isAfter(
              startOfMonth.subtract(const Duration(days: 1)),
            ) &&
            transaction.date.isBefore(
              endOfMonth.add(const Duration(days: 1)),
            ) &&
            transaction.type == TransactionType.expense) {
          final category = transaction.category.name;
          categoryTotals[category] =
              (categoryTotals[category] ?? 0) + transaction.amount;
        }
      }

      return categoryTotals;
    } catch (e) {
      print('Error en getExpensesByCategory: $e');
      return {};
    }
  }

  // Generar ID único para transacción
  String generateTransactionId() {
    return _firestore.collection('transactions').doc().id;
  }

  // Método para obtener categorías por tipo
  List<TransactionCategory> getCategoriesForType(TransactionType type) {
    if (type == TransactionType.income) {
      return [TransactionCategory.salary, TransactionCategory.other];
    } else {
      return [
        TransactionCategory.food,
        TransactionCategory.transport,
        TransactionCategory.utilities,
        TransactionCategory.other,
      ];
    }
  }

  // Método para obtener nombre de categoría
  String getCategoryName(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.salary:
        return 'Salario';
      case TransactionCategory.food:
        return 'Comida';
      case TransactionCategory.transport:
        return 'Transporte';
      case TransactionCategory.utilities:
        return 'Luz/Agua';
      case TransactionCategory.other:
        return 'Otros';
    }
  }
}
