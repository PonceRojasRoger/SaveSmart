import '../models/bolivian_bank_model.dart';
import 'dart:math';

class BolivianBankService {
  static final BolivianBankService _instance = BolivianBankService._internal();
  factory BolivianBankService() => _instance;
  BolivianBankService._internal();

  // Base de datos simulada de bancos bolivianos con tasas actualizadas (2024)
  List<BolivianBank> _bolivianBanks = [];

  // Inicializar datos de bancos bolivianos
  void initializeBankData() {
    _bolivianBanks = [
      // Banco Nacional de Bolivia (BNB)
      BolivianBank(
        id: 'bnb',
        name: 'Banco Nacional de Bolivia',
        shortName: 'BNB',
        bankType: BankType.development,
        loanRates: {
          LoanType.personal: BankRate(
            minRate: 18.5,
            maxRate: 24.0,
            averageRate: 21.25,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 60,
            minAmount: 1000,
            maxAmount: 200000,
          ),
          LoanType.housing: BankRate(
            minRate: 10.5,
            maxRate: 14.5,
            averageRate: 12.5,
            currency: 'BOB',
            minTerm: 60,
            maxTerm: 300,
            minAmount: 50000,
            maxAmount: 2000000,
          ),
          LoanType.automotive: BankRate(
            minRate: 14.0,
            maxRate: 18.5,
            averageRate: 16.25,
            currency: 'BOB',
            minTerm: 12,
            maxTerm: 84,
            minAmount: 30000,
            maxAmount: 500000,
          ),
        },
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.5,
            maxRate: 2.5,
            averageRate: 2.0,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 100,
            maxAmount: 1000000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 4.5,
            maxRate: 7.5,
            averageRate: 6.0,
            currency: 'BOB',
            minTerm: 3,
            maxTerm: 36,
            minAmount: 5000,
            maxAmount: 5000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco Mercantil Santa Cruz (BMSC)
      BolivianBank(
        id: 'bmsc',
        name: 'Banco Mercantil Santa Cruz',
        shortName: 'BMSC',
        bankType: BankType.commercial,
        loanRates: {
          LoanType.personal: BankRate(
            minRate: 19.0,
            maxRate: 26.0,
            averageRate: 22.5,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 48,
            minAmount: 2000,
            maxAmount: 300000,
          ),
          LoanType.housing: BankRate(
            minRate: 11.0,
            maxRate: 15.0,
            averageRate: 13.0,
            currency: 'BOB',
            minTerm: 60,
            maxTerm: 360,
            minAmount: 80000,
            maxAmount: 3000000,
          ),
          LoanType.business: BankRate(
            minRate: 12.5,
            maxRate: 20.0,
            averageRate: 16.25,
            currency: 'BOB',
            minTerm: 12,
            maxTerm: 120,
            minAmount: 10000,
            maxAmount: 1000000,
          ),
        },
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.8,
            maxRate: 3.0,
            averageRate: 2.4,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 50,
            maxAmount: 2000000,
          ),
          DepositType.current: BankRate(
            minRate: 0.5,
            maxRate: 1.5,
            averageRate: 1.0,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 500,
            maxAmount: 5000000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 5.0,
            maxRate: 8.5,
            averageRate: 6.75,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 60,
            minAmount: 10000,
            maxAmount: 10000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco de Crédito de Bolivia (BCP)
      BolivianBank(
        id: 'bcp',
        name: 'Banco de Crédito de Bolivia',
        shortName: 'BCP',
        bankType: BankType.commercial,
        loanRates: {
          LoanType.personal: BankRate(
            minRate: 17.5,
            maxRate: 23.5,
            averageRate: 20.5,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 60,
            minAmount: 1500,
            maxAmount: 250000,
          ),
          LoanType.housing: BankRate(
            minRate: 10.8,
            maxRate: 14.2,
            averageRate: 12.5,
            currency: 'BOB',
            minTerm: 60,
            maxTerm: 300,
            minAmount: 60000,
            maxAmount: 2500000,
          ),
          LoanType.automotive: BankRate(
            minRate: 13.5,
            maxRate: 17.8,
            averageRate: 15.65,
            currency: 'BOB',
            minTerm: 12,
            maxTerm: 72,
            minAmount: 25000,
            maxAmount: 400000,
          ),
          LoanType.microCredit: BankRate(
            minRate: 22.0,
            maxRate: 35.0,
            averageRate: 28.5,
            currency: 'BOB',
            minTerm: 3,
            maxTerm: 24,
            minAmount: 500,
            maxAmount: 50000,
          ),
        },
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.2,
            maxRate: 2.8,
            averageRate: 2.0,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 100,
            maxAmount: 1500000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 4.8,
            maxRate: 8.0,
            averageRate: 6.4,
            currency: 'BOB',
            minTerm: 3,
            maxTerm: 48,
            minAmount: 8000,
            maxAmount: 8000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco Unión S.A.
      BolivianBank(
        id: 'union',
        name: 'Banco Unión S.A.',
        shortName: 'Banco Unión',
        bankType: BankType.commercial,
        loanRates: {
          LoanType.personal: BankRate(
            minRate: 18.0,
            maxRate: 25.0,
            averageRate: 21.5,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 48,
            minAmount: 1000,
            maxAmount: 180000,
          ),
          LoanType.housing: BankRate(
            minRate: 11.2,
            maxRate: 15.5,
            averageRate: 13.35,
            currency: 'BOB',
            minTerm: 48,
            maxTerm: 240,
            minAmount: 40000,
            maxAmount: 1800000,
          ),
          LoanType.business: BankRate(
            minRate: 13.0,
            maxRate: 22.0,
            averageRate: 17.5,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 84,
            minAmount: 5000,
            maxAmount: 800000,
          ),
        },
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.0,
            maxRate: 2.5,
            averageRate: 1.75,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 50,
            maxAmount: 1000000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 4.2,
            maxRate: 7.8,
            averageRate: 6.0,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 36,
            minAmount: 5000,
            maxAmount: 5000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Cooperativa de Ahorro y Crédito Jesús Nazareno
      BolivianBank(
        id: 'cac_jn',
        name: 'Cooperativa de Ahorro y Crédito Jesús Nazareno',
        shortName: 'CAC Jesús Nazareno',
        bankType: BankType.cooperative,
        loanRates: {
          LoanType.personal: BankRate(
            minRate: 16.5,
            maxRate: 22.0,
            averageRate: 19.25,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 36,
            minAmount: 1000,
            maxAmount: 150000,
          ),
          LoanType.microCredit: BankRate(
            minRate: 20.0,
            maxRate: 30.0,
            averageRate: 25.0,
            currency: 'BOB',
            minTerm: 3,
            maxTerm: 18,
            minAmount: 500,
            maxAmount: 30000,
          ),
        },
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 2.0,
            maxRate: 4.0,
            averageRate: 3.0,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 50,
            maxAmount: 500000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 5.5,
            maxRate: 9.0,
            averageRate: 7.25,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 24,
            minAmount: 2000,
            maxAmount: 2000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco Ganadero
      BolivianBank(
        id: 'ganadero',
        name: 'Banco Ganadero S.A.',
        shortName: 'Banco Ganadero',
        bankType: BankType.commercial,
        loanRates: {},
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.5,
            maxRate: 2.8,
            averageRate: 2.15,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 100,
            maxAmount: 1500000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 4.8,
            maxRate: 7.8,
            averageRate: 6.3,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 48,
            minAmount: 8000,
            maxAmount: 8000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco Económico
      BolivianBank(
        id: 'economico',
        name: 'Banco Económico S.A.',
        shortName: 'Banco Económico',
        bankType: BankType.commercial,
        loanRates: {},
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.2,
            maxRate: 2.5,
            averageRate: 1.85,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 50,
            maxAmount: 1000000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 4.5,
            maxRate: 7.2,
            averageRate: 5.85,
            currency: 'BOB',
            minTerm: 3,
            maxTerm: 36,
            minAmount: 5000,
            maxAmount: 6000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco FIE
      BolivianBank(
        id: 'fie',
        name: 'Banco FIE S.A.',
        shortName: 'Banco FIE',
        bankType: BankType.commercial,
        loanRates: {},
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.8,
            maxRate: 3.2,
            averageRate: 2.5,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 20,
            maxAmount: 800000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 5.2,
            maxRate: 8.0,
            averageRate: 6.6,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 36,
            minAmount: 3000,
            maxAmount: 5000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco Fortaleza
      BolivianBank(
        id: 'fortaleza',
        name: 'Banco Fortaleza S.A.',
        shortName: 'Banco Fortaleza',
        bankType: BankType.commercial,
        loanRates: {},
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.5,
            maxRate: 2.9,
            averageRate: 2.2,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 100,
            maxAmount: 900000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 4.7,
            maxRate: 7.5,
            averageRate: 6.1,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 42,
            minAmount: 7000,
            maxAmount: 7000000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco Solidario
      BolivianBank(
        id: 'solidario',
        name: 'Banco Solidario S.A.',
        shortName: 'Banco Solidario',
        bankType: BankType.commercial,
        loanRates: {},
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.6,
            maxRate: 2.7,
            averageRate: 2.15,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 50,
            maxAmount: 850000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 4.9,
            maxRate: 7.6,
            averageRate: 6.25,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 36,
            minAmount: 4000,
            maxAmount: 4500000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),

      // Banco Pyme Ecofuturo
      BolivianBank(
        id: 'ecofuturo',
        name: 'Banco Pyme Ecofuturo',
        shortName: 'Ecofuturo',
        bankType: BankType.commercial,
        loanRates: {},
        depositRates: {
          DepositType.savings: BankRate(
            minRate: 1.7,
            maxRate: 3.0,
            averageRate: 2.35,
            currency: 'BOB',
            minTerm: 1,
            maxTerm: 12,
            minAmount: 50,
            maxAmount: 950000,
          ),
          DepositType.fixedTerm: BankRate(
            minRate: 5.0,
            maxRate: 7.9,
            averageRate: 6.45,
            currency: 'BOB',
            minTerm: 6,
            maxTerm: 48,
            minAmount: 6000,
            maxAmount: 6500000,
          ),
        },
        lastUpdated: DateTime.now(),
      ),
    ];
  }

  // Obtener todos los bancos
  List<BolivianBank> getAllBanks() {
    if (_bolivianBanks.isEmpty) {
      initializeBankData();
    }
    return _bolivianBanks;
  }

  // Obtener banco por ID
  BolivianBank? getBankById(String bankId) {
    return _bolivianBanks.firstWhere(
      (bank) => bank.id == bankId,
      orElse: () => throw Exception('Banco no encontrado'),
    );
  }

  // Obtener mejores tasas de préstamo por tipo
  List<BankLoanOffer> getBestLoanRates({
    required LoanType loanType,
    required double amount,
    required int termMonths,
  }) {
    final offers = <BankLoanOffer>[];

    for (final bank in getAllBanks()) {
      final loanRate = bank.loanRates[loanType];
      if (loanRate != null &&
          amount >= loanRate.minAmount &&
          amount <= loanRate.maxAmount &&
          termMonths >= loanRate.minTerm &&
          termMonths <= loanRate.maxTerm) {
        offers.add(
          BankLoanOffer(
            bank: bank,
            loanType: loanType,
            interestRate: loanRate.averageRate,
            monthlyPayment: calculateMonthlyPayment(
              amount,
              loanRate.averageRate,
              termMonths,
            ),
            totalInterest: calculateTotalInterest(
              amount,
              loanRate.averageRate,
              termMonths,
            ),
          ),
        );
      }
    }

    // Ordenar por tasa de interés (menor a mayor)
    offers.sort((a, b) => a.interestRate.compareTo(b.interestRate));
    return offers;
  }

  // Obtener mejores tasas de depósito
  List<BankDepositOffer> getBestDepositRates({
    required DepositType depositType,
    required double amount,
    required int termMonths,
  }) {
    final offers = <BankDepositOffer>[];

    for (final bank in getAllBanks()) {
      final depositRate = bank.depositRates[depositType];
      if (depositRate != null &&
          amount >= depositRate.minAmount &&
          amount <= depositRate.maxAmount &&
          termMonths >= depositRate.minTerm &&
          termMonths <= depositRate.maxTerm) {
        final finalAmount = calculateCompoundInterest(
          amount,
          depositRate.averageRate,
          termMonths,
        );

        offers.add(
          BankDepositOffer(
            bank: bank,
            depositType: depositType,
            interestRate: depositRate.averageRate,
            finalAmount: finalAmount,
            totalInterest: finalAmount - amount,
          ),
        );
      }
    }

    // Ordenar por tasa de interés (mayor a menor)
    offers.sort((a, b) => b.interestRate.compareTo(a.interestRate));
    return offers;
  }

  // Calcular pago mensual de préstamo
  double calculateMonthlyPayment(double amount, double annualRate, int months) {
    if (annualRate == 0) return amount / months;

    final monthlyRate = annualRate / 100 / 12;
    final numerator = amount * monthlyRate * pow(1 + monthlyRate, months);
    final denominator = pow(1 + monthlyRate, months) - 1;

    return numerator / denominator;
  }

  // Calcular interés total del préstamo
  double calculateTotalInterest(double amount, double annualRate, int months) {
    final monthlyPayment = calculateMonthlyPayment(amount, annualRate, months);
    return (monthlyPayment * months) - amount;
  }

  // Calcular interés compuesto para depósitos
  double calculateCompoundInterest(
    double principal,
    double annualRate,
    int months,
  ) {
    final monthlyRate = annualRate / 100 / 12;
    return principal * pow(1 + monthlyRate, months);
  }

  // Generar simulación completa de préstamo
  LoanSimulation generateLoanSimulation({
    required String userId,
    required String bankId,
    required LoanType loanType,
    required double amount,
    required int termMonths,
  }) {
    final bank = getBankById(bankId);
    if (bank == null) {
      throw Exception('Banco no encontrado');
    }

    final loanRate = bank.loanRates[loanType];
    if (loanRate == null) {
      throw Exception('Tipo de préstamo no disponible en este banco');
    }

    final interestRate = loanRate.averageRate;
    final monthlyPayment = calculateMonthlyPayment(
      amount,
      interestRate,
      termMonths,
    );
    final totalInterest = calculateTotalInterest(
      amount,
      interestRate,
      termMonths,
    );
    final totalPayment = amount + totalInterest;

    // Generar tabla de amortización
    final paymentSchedule = <PaymentSchedule>[];
    double remainingBalance = amount;
    final monthlyInterestRate = interestRate / 100 / 12;

    for (int i = 1; i <= termMonths; i++) {
      final interestPayment = remainingBalance * monthlyInterestRate;
      final principalPayment = monthlyPayment - interestPayment;
      remainingBalance -= principalPayment;

      paymentSchedule.add(
        PaymentSchedule(
          paymentNumber: i,
          paymentDate: DateTime.now().add(Duration(days: 30 * i)),
          principalPayment: principalPayment,
          interestPayment: interestPayment,
          totalPayment: monthlyPayment,
          remainingBalance: max(0, remainingBalance),
        ),
      );
    }

    return LoanSimulation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      bankId: bankId,
      loanType: loanType,
      amount: amount,
      termMonths: termMonths,
      interestRate: interestRate,
      monthlyPayment: monthlyPayment,
      totalInterest: totalInterest,
      totalPayment: totalPayment,
      paymentSchedule: paymentSchedule,
      createdAt: DateTime.now(),
    );
  }
}

// Clases auxiliares para ofertas
class BankLoanOffer {
  final BolivianBank bank;
  final LoanType loanType;
  final double interestRate;
  final double monthlyPayment;
  final double totalInterest;

  BankLoanOffer({
    required this.bank,
    required this.loanType,
    required this.interestRate,
    required this.monthlyPayment,
    required this.totalInterest,
  });
}

class BankDepositOffer {
  final BolivianBank bank;
  final DepositType depositType;
  final double interestRate;
  final double finalAmount;
  final double totalInterest;

  BankDepositOffer({
    required this.bank,
    required this.depositType,
    required this.interestRate,
    required this.finalAmount,
    required this.totalInterest,
  });
}
