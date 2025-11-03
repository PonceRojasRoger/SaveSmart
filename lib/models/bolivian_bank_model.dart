enum BankType {
  commercial, // Banco comercial
  development, // Banco de desarrollo
  cooperative, // Cooperativa de ahorro
  mutual, // Mutual de ahorro
}

enum LoanType {
  personal, // Préstamo personal
  housing, // Préstamo de vivienda
  automotive, // Préstamo automotriz
  business, // Préstamo empresarial
  microCredit, // Microcrédito
}

enum DepositType {
  savings, // Caja de ahorro
  current, // Cuenta corriente
  fixedTerm, // Depósito a plazo fijo
}

class BolivianBank {
  final String id;
  final String name;
  final String shortName;
  final BankType bankType;
  final Map<LoanType, BankRate> loanRates;
  final Map<DepositType, BankRate> depositRates;
  final DateTime lastUpdated;

  BolivianBank({
    required this.id,
    required this.name,
    required this.shortName,
    required this.bankType,
    required this.loanRates,
    required this.depositRates,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'bankType': bankType.name,
      'loanRates': loanRates.map(
        (key, value) => MapEntry(key.name, value.toMap()),
      ),
      'depositRates': depositRates.map(
        (key, value) => MapEntry(key.name, value.toMap()),
      ),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory BolivianBank.fromMap(Map<String, dynamic> map) {
    return BolivianBank(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      shortName: map['shortName'] ?? '',
      bankType: BankType.values.firstWhere(
        (e) => e.name == map['bankType'],
        orElse: () => BankType.commercial,
      ),
      loanRates: Map<LoanType, BankRate>.from(
        (map['loanRates'] as Map).map(
          (key, value) => MapEntry(
            LoanType.values.firstWhere(
              (e) => e.name == key,
              orElse: () => LoanType.personal,
            ),
            BankRate.fromMap(Map<String, dynamic>.from(value)),
          ),
        ),
      ),
      depositRates: Map<DepositType, BankRate>.from(
        (map['depositRates'] as Map).map(
          (key, value) => MapEntry(
            DepositType.values.firstWhere(
              (e) => e.name == key,
              orElse: () => DepositType.savings,
            ),
            BankRate.fromMap(Map<String, dynamic>.from(value)),
          ),
        ),
      ),
      lastUpdated: DateTime.parse(map['lastUpdated']),
    );
  }
}

class BankRate {
  final double minRate;
  final double maxRate;
  final double averageRate;
  final String currency; // BOB (Bolivianos) o USD
  final int minTerm; // En meses
  final int maxTerm; // En meses
  final double minAmount;
  final double maxAmount;

  BankRate({
    required this.minRate,
    required this.maxRate,
    required this.averageRate,
    required this.currency,
    required this.minTerm,
    required this.maxTerm,
    required this.minAmount,
    required this.maxAmount,
  });

  Map<String, dynamic> toMap() {
    return {
      'minRate': minRate,
      'maxRate': maxRate,
      'averageRate': averageRate,
      'currency': currency,
      'minTerm': minTerm,
      'maxTerm': maxTerm,
      'minAmount': minAmount,
      'maxAmount': maxAmount,
    };
  }

  factory BankRate.fromMap(Map<String, dynamic> map) {
    return BankRate(
      minRate: map['minRate']?.toDouble() ?? 0.0,
      maxRate: map['maxRate']?.toDouble() ?? 0.0,
      averageRate: map['averageRate']?.toDouble() ?? 0.0,
      currency: map['currency'] ?? 'BOB',
      minTerm: map['minTerm']?.toInt() ?? 1,
      maxTerm: map['maxTerm']?.toInt() ?? 12,
      minAmount: map['minAmount']?.toDouble() ?? 0.0,
      maxAmount: map['maxAmount']?.toDouble() ?? 0.0,
    );
  }
}

class LoanSimulation {
  final String id;
  final String userId;
  final String bankId;
  final LoanType loanType;
  final double amount;
  final int termMonths;
  final double interestRate;
  final double monthlyPayment;
  final double totalInterest;
  final double totalPayment;
  final List<PaymentSchedule> paymentSchedule;
  final DateTime createdAt;

  LoanSimulation({
    required this.id,
    required this.userId,
    required this.bankId,
    required this.loanType,
    required this.amount,
    required this.termMonths,
    required this.interestRate,
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalPayment,
    required this.paymentSchedule,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'bankId': bankId,
      'loanType': loanType.name,
      'amount': amount,
      'termMonths': termMonths,
      'interestRate': interestRate,
      'monthlyPayment': monthlyPayment,
      'totalInterest': totalInterest,
      'totalPayment': totalPayment,
      'paymentSchedule': paymentSchedule.map((e) => e.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LoanSimulation.fromMap(Map<String, dynamic> map) {
    return LoanSimulation(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      bankId: map['bankId'] ?? '',
      loanType: LoanType.values.firstWhere(
        (e) => e.name == map['loanType'],
        orElse: () => LoanType.personal,
      ),
      amount: map['amount']?.toDouble() ?? 0.0,
      termMonths: map['termMonths']?.toInt() ?? 0,
      interestRate: map['interestRate']?.toDouble() ?? 0.0,
      monthlyPayment: map['monthlyPayment']?.toDouble() ?? 0.0,
      totalInterest: map['totalInterest']?.toDouble() ?? 0.0,
      totalPayment: map['totalPayment']?.toDouble() ?? 0.0,
      paymentSchedule: List<PaymentSchedule>.from(
        (map['paymentSchedule'] as List).map(
          (x) => PaymentSchedule.fromMap(Map<String, dynamic>.from(x)),
        ),
      ),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class PaymentSchedule {
  final int paymentNumber;
  final DateTime paymentDate;
  final double principalPayment;
  final double interestPayment;
  final double totalPayment;
  final double remainingBalance;

  PaymentSchedule({
    required this.paymentNumber,
    required this.paymentDate,
    required this.principalPayment,
    required this.interestPayment,
    required this.totalPayment,
    required this.remainingBalance,
  });

  Map<String, dynamic> toMap() {
    return {
      'paymentNumber': paymentNumber,
      'paymentDate': paymentDate.toIso8601String(),
      'principalPayment': principalPayment,
      'interestPayment': interestPayment,
      'totalPayment': totalPayment,
      'remainingBalance': remainingBalance,
    };
  }

  factory PaymentSchedule.fromMap(Map<String, dynamic> map) {
    return PaymentSchedule(
      paymentNumber: map['paymentNumber']?.toInt() ?? 0,
      paymentDate: DateTime.parse(map['paymentDate']),
      principalPayment: map['principalPayment']?.toDouble() ?? 0.0,
      interestPayment: map['interestPayment']?.toDouble() ?? 0.0,
      totalPayment: map['totalPayment']?.toDouble() ?? 0.0,
      remainingBalance: map['remainingBalance']?.toDouble() ?? 0.0,
    );
  }
}
