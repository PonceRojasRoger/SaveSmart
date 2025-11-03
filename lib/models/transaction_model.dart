enum TransactionType { income, expense }

enum TransactionCategory {
  // Ingresos
  salary, // Salario
  // Gastos
  food, // Comida
  transport, // Transporte
  utilities, // Luz/Agua
  other, // Otros
}

class TransactionModel {
  final String id;
  final String userId;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final String description;
  final DateTime date;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.category,
    required this.description,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'type': type.name,
      'category': category.name,
      'description': description,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    // Manejar amount - puede venir como int o double
    double amountValue = 0.0;
    if (map['amount'] != null) {
      if (map['amount'] is double) {
        amountValue = map['amount'];
      } else if (map['amount'] is int) {
        amountValue = (map['amount'] as int).toDouble();
      } else if (map['amount'] is String) {
        amountValue = double.tryParse(map['amount']) ?? 0.0;
      } else {
        amountValue = (map['amount'] ?? 0).toDouble();
      }
    }

    // Manejar date - puede venir como String, DateTime o Timestamp
    DateTime dateValue;
    if (map['date'] == null) {
      dateValue = DateTime.now();
    } else if (map['date'] is String) {
      try {
        dateValue = DateTime.parse(map['date']);
      } catch (e) {
        print('⚠️ Error parseando fecha String: ${map['date']} - $e');
        dateValue = DateTime.now();
      }
    } else if (map['date'] is DateTime) {
      dateValue = map['date'];
    } else {
      // Puede ser Timestamp de Firestore
      try {
        dateValue = (map['date'] as dynamic).toDate();
      } catch (e) {
        print('⚠️ Error parseando fecha Timestamp: ${map['date']} - $e');
        dateValue = DateTime.now();
      }
    }

    // Manejar createdAt similar a date
    DateTime createdAtValue;
    if (map['createdAt'] == null) {
      createdAtValue = DateTime.now();
    } else if (map['createdAt'] is String) {
      try {
        createdAtValue = DateTime.parse(map['createdAt']);
      } catch (e) {
        createdAtValue = DateTime.now();
      }
    } else if (map['createdAt'] is DateTime) {
      createdAtValue = map['createdAt'];
    } else {
      try {
        createdAtValue = (map['createdAt'] as dynamic).toDate();
      } catch (e) {
        createdAtValue = DateTime.now();
      }
    }

    return TransactionModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      amount: amountValue,
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TransactionType.expense,
      ),
      category: TransactionCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => TransactionCategory.other,
      ),
      description: map['description'] ?? '',
      date: dateValue,
      createdAt: createdAtValue,
    );
  }

  TransactionModel copyWith({
    String? id,
    String? userId,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    String? description,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
