import 'dart:math';
import '../models/transaction_model.dart';
import '../models/financial_prediction_model.dart';
import 'monthly_totals_service.dart';
import 'transaction_service.dart';

class FinancialAIService {
  static const int _minimumDataPoints = 10;
  final MonthlyTotalsService _monthlyTotalsService = MonthlyTotalsService();
  final TransactionService _transactionService = TransactionService();

  // Función auxiliar para calcular promedio
  double _calculateAverage(List<double> values) {
    if (values.isEmpty) return 0.0;
    return values.fold(0.0, (a, b) => a + b) / values.length;
  }

  // Función auxiliar para calcular promedio de un Iterable
  double _calculateAverageFromIterable(Iterable<double> values) {
    if (values.isEmpty) return 0.0;
    return values.fold(0.0, (a, b) => a + b) / values.length;
  }

  // Método principal para generar predicción con datos de Firebase
  Future<FinancialPrediction> generateFinancialPredictionFromFirebase({
    required String userId,
    required DateTime targetDate,
  }) async {
    try {
      // Obtener datos históricos de Firebase
      final historicalTransactions = await _transactionService
          .getUserTransactionsList(userId);

      // Asegurar que tenemos totales mensuales actualizados
      await _monthlyTotalsService.recalculateRecentMonths(userId);

      return await generateFinancialPrediction(
        userId: userId,
        historicalTransactions: historicalTransactions,
        targetDate: targetDate,
      );
    } catch (e) {
      print('Error generando predicción desde Firebase: $e');
      return _generateBasicPrediction(userId, targetDate);
    }
  }

  // Predicción de gastos futuros basada en patrones históricos
  Future<FinancialPrediction> generateFinancialPrediction({
    required String userId,
    required List<TransactionModel> historicalTransactions,
    required DateTime targetDate,
  }) async {
    try {
      print('🔍 Generando predicción para usuario: $userId');
      print(
        '📊 Total de transacciones históricas: ${historicalTransactions.length}',
      );

      // Si hay menos de 10 transacciones, usar todas las disponibles
      if (historicalTransactions.length < _minimumDataPoints) {
        print(
          '⚠️ Menos de $_minimumDataPoints transacciones. Usando todas las disponibles: ${historicalTransactions.length}',
        );

        // Aún así intentar generar una predicción básica con los datos disponibles
        if (historicalTransactions.isEmpty) {
          print('❌ No hay transacciones disponibles');
          return _generateBasicPrediction(userId, targetDate);
        }

        // Generar predicción con los datos limitados disponibles
        final predictedIncome = _predictIncome(historicalTransactions);
        final categoryPredictions = _predictCategorySpending(
          historicalTransactions,
        );
        final predictedExpenses = categoryPredictions.values.fold(
          0.0,
          (a, b) => a + b,
        );
        final predictedSavings = predictedIncome - predictedExpenses;
        final currentBalance = _calculateCurrentBalance(historicalTransactions);
        final projectedBalance = currentBalance + predictedSavings;
        final confidenceScore = historicalTransactions.length >= 5 ? 0.5 : 0.3;

        return FinancialPrediction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          predictionDate: targetDate,
          predictedIncome: predictedIncome,
          predictedExpenses: predictedExpenses,
          predictedSavings: predictedSavings,
          currentBalance: currentBalance,
          projectedBalance: projectedBalance,
          categoryPredictions: categoryPredictions,
          confidenceScore: confidenceScore,
          recommendations: [
            'Con más datos históricos podrás obtener predicciones más precisas.',
            'Se recomienda registrar al menos 10 transacciones para análisis detallados.',
          ],
          createdAt: DateTime.now(),
        );
      }

      // Filtrar transacciones de los últimos 6 meses para mejor precisión
      final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
      final recentTransactions = historicalTransactions
          .where((t) => t.date.isAfter(sixMonthsAgo))
          .toList();

      print(
        '📅 Transacciones de los últimos 6 meses: ${recentTransactions.length}',
      );

      // Si hay pocas transacciones recientes, usar todas las históricas
      final transactionsToUse = recentTransactions.length >= 5
          ? recentTransactions
          : historicalTransactions;

      print(
        '✅ Usando ${transactionsToUse.length} transacciones para la predicción',
      );

      // Análisis de tendencias por categoría
      final categoryPredictions = _predictCategorySpending(transactionsToUse);

      // Predicción de ingresos
      final predictedIncome = _predictIncome(transactionsToUse);

      // Predicción de gastos totales
      final predictedExpenses = categoryPredictions.values.fold(
        0.0,
        (a, b) => a + b,
      );

      // Predicción de ahorros
      final predictedSavings = predictedIncome - predictedExpenses;

      // Calcular balance actual (total acumulado hasta ahora)
      final currentBalance = _calculateCurrentBalance(historicalTransactions);
      print(
        '💰 Balance actual calculado: ${currentBalance.toStringAsFixed(2)} Bs.',
      );

      // Balance proyectado para el próximo mes
      final projectedBalance = currentBalance + predictedSavings;
      print(
        '📊 Balance proyectado para ${targetDate.month}/${targetDate.year}: ${projectedBalance.toStringAsFixed(2)} Bs.',
      );

      // Calcular confianza basada en consistencia de datos
      final confidenceScore = _calculateConfidence(transactionsToUse);

      // Generar recomendaciones incluyendo el balance actual
      final recommendations = _generateRecommendations(
        transactionsToUse,
        predictedIncome,
        predictedExpenses,
        categoryPredictions,
        currentBalance,
        projectedBalance,
      );

      return FinancialPrediction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        predictionDate: targetDate,
        predictedIncome: predictedIncome,
        predictedExpenses: predictedExpenses,
        predictedSavings: predictedSavings,
        currentBalance: currentBalance,
        projectedBalance: projectedBalance,
        categoryPredictions: categoryPredictions,
        confidenceScore: confidenceScore,
        recommendations: recommendations,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      return _generateBasicPrediction(userId, targetDate);
    }
  }

  // Método principal para análisis con datos de Firebase
  Future<FinancialAnalysis> analyzeSpendingPatternsFromFirebase({
    required String userId,
  }) async {
    try {
      // Obtener transacciones de Firebase
      final transactions = await _transactionService.getUserTransactionsList(
        userId,
      );

      return analyzeSpendingPatterns(
        userId: userId,
        transactions: transactions,
      );
    } catch (e) {
      print('Error analizando patrones desde Firebase: $e');
      return _generateBasicAnalysis(userId);
    }
  }

  // Análisis de patrones de gasto del usuario
  FinancialAnalysis analyzeSpendingPatterns({
    required String userId,
    required List<TransactionModel> transactions,
  }) {
    final insights = <String>[];
    final analysisData = <String, dynamic>{};

    // Análisis por categoría
    final categoryStats = _calculateCategoryStatistics(transactions);
    analysisData['categoryBreakdown'] = categoryStats;

    // Detectar categoría con mayor gasto
    final highestSpendingCategory = categoryStats.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );
    insights.add(
      'Tu mayor gasto es en ${_getCategoryName(highestSpendingCategory.key)}: ${highestSpendingCategory.value.toStringAsFixed(2)} Bs.',
    );

    // Análisis de tendencias mensuales
    final monthlyTrends = _calculateMonthlyTrends(transactions);
    analysisData['monthlyTrends'] = monthlyTrends;

    if (monthlyTrends.isNotEmpty) {
      final avgMonthlySpending = _calculateAverageFromIterable(
        monthlyTrends.values,
      );
      final lastMonthSpending = monthlyTrends.values.last;

      if (lastMonthSpending > avgMonthlySpending * 1.2) {
        insights.add(
          'Tus gastos del último mes están 20% por encima de tu promedio.',
        );
      } else if (lastMonthSpending < avgMonthlySpending * 0.8) {
        insights.add(
          '¡Excelente! Tus gastos del último mes están 20% por debajo de tu promedio.',
        );
      }
    }

    // Detectar patrones de gasto irregulares
    final irregularPatterns = _detectIrregularSpending(transactions);
    if (irregularPatterns.isNotEmpty) {
      insights.addAll(irregularPatterns);
    }

    // Calcular score de salud financiera (0-100)
    final healthScore = _calculateFinancialHealthScore(transactions);
    analysisData['healthScore'] = healthScore;

    return FinancialAnalysis(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      analysisType: AnalysisType.spending_pattern,
      analysisData: analysisData,
      insights: insights,
      score: healthScore,
      analysisDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  // Predicción específica para cada categoría de gasto
  Map<TransactionCategory, double> _predictCategorySpending(
    List<TransactionModel> transactions,
  ) {
    final categoryTotals = <TransactionCategory, List<double>>{};

    // Agrupar gastos por categoría y mes
    for (final category in TransactionCategory.values) {
      final categoryTransactions = transactions
          .where(
            (t) => t.category == category && t.type == TransactionType.expense,
          )
          .toList();

      if (categoryTransactions.isNotEmpty) {
        final monthlyTotals = <String, double>{};

        for (final transaction in categoryTransactions) {
          final monthKey = '${transaction.date.year}-${transaction.date.month}';
          monthlyTotals[monthKey] =
              (monthlyTotals[monthKey] ?? 0) + transaction.amount;
        }

        categoryTotals[category] = monthlyTotals.values.toList();
      }
    }

    // Calcular predicciones usando regresión lineal simple
    final predictions = <TransactionCategory, double>{};

    for (final entry in categoryTotals.entries) {
      final values = entry.value;
      if (values.length >= 3) {
        // Usar trending para predicción
        final prediction = _calculateLinearTrend(values);
        predictions[entry.key] = prediction;
      } else if (values.isNotEmpty) {
        // Usar promedio si hay pocos datos
        predictions[entry.key] = _calculateAverage(values);
      }
    }

    return predictions;
  }

  double _predictIncome(List<TransactionModel> transactions) {
    final incomeTransactions = transactions
        .where((t) => t.type == TransactionType.income)
        .toList();

    if (incomeTransactions.isEmpty) return 0.0;

    // Agrupar ingresos por mes
    final monthlyIncomes = <String, double>{};

    for (final transaction in incomeTransactions) {
      final monthKey = '${transaction.date.year}-${transaction.date.month}';
      monthlyIncomes[monthKey] =
          (monthlyIncomes[monthKey] ?? 0) + transaction.amount;
    }

    final incomeList = monthlyIncomes.values.toList();

    if (incomeList.length >= 3) {
      return _calculateLinearTrend(incomeList);
    } else {
      return _calculateAverage(incomeList);
    }
  }

  double _calculateLinearTrend(List<double> values) {
    if (values.length < 2) return values.isNotEmpty ? values.first : 0.0;

    final n = values.length;
    final indices = List.generate(n, (i) => i.toDouble());

    final sumX = indices.fold(0.0, (a, b) => a + b);
    final sumY = values.fold(0.0, (a, b) => a + b);
    final sumXY = indices.asMap().entries.fold(
      0.0,
      (sum, entry) => sum + (entry.key * values[entry.key]),
    );
    final sumX2 = indices.fold(0.0, (a, b) => a + (b * b));

    final slope = (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX);
    final intercept = (sumY - slope * sumX) / n;

    // Predicción para el siguiente período
    return slope * n + intercept;
  }

  double _calculateConfidence(List<TransactionModel> transactions) {
    if (transactions.length < _minimumDataPoints) return 0.3;

    // Calcular consistencia basada en variación de gastos mensuales
    final monthlyTotals = <String, double>{};

    for (final transaction in transactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      final monthKey = '${transaction.date.year}-${transaction.date.month}';
      monthlyTotals[monthKey] =
          (monthlyTotals[monthKey] ?? 0) + transaction.amount;
    }

    if (monthlyTotals.length < 3) return 0.4;

    final values = monthlyTotals.values.toList();
    final mean = _calculateAverage(values);
    final variance =
        values.fold(0.0, (sum, value) => sum + pow(value - mean, 2)) /
        values.length;
    final standardDeviation = sqrt(variance);
    final coefficientOfVariation = standardDeviation / mean;

    // Convertir coeficiente de variación a score de confianza (0-1)
    return max(0.3, min(1.0, 1.0 - coefficientOfVariation));
  }

  // Calcular balance actual total
  double _calculateCurrentBalance(List<TransactionModel> transactions) {
    double totalIncome = 0.0;
    double totalExpenses = 0.0;

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        totalIncome += transaction.amount;
      } else {
        totalExpenses += transaction.amount;
      }
    }

    return totalIncome - totalExpenses;
  }

  List<String> _generateRecommendations(
    List<TransactionModel> transactions,
    double predictedIncome,
    double predictedExpenses,
    Map<TransactionCategory, double> categoryPredictions,
    double currentBalance,
    double projectedBalance,
  ) {
    final recommendations = <String>[];

    // Recomendación de ahorro
    final savingsRate = predictedIncome > 0
        ? (predictedIncome - predictedExpenses) / predictedIncome
        : 0;
    if (savingsRate < 0.1) {
      recommendations.add(
        'Se recomienda ahorrar al menos el 10% de tus ingresos.',
      );
    } else if (savingsRate > 0.3) {
      recommendations.add(
        '¡Excelente! Tienes un buen nivel de ahorro. Considera invertir el excedente.',
      );
    }

    // Recomendaciones basadas en el balance actual
    if (currentBalance < 0) {
      recommendations.add(
        '⚠️ Tienes un balance negativo de ${currentBalance.abs().toStringAsFixed(2)} Bs. Se recomienda reducir gastos inmediatamente.',
      );
    } else if (currentBalance > 0 && currentBalance < predictedExpenses) {
      recommendations.add(
        'Tu balance actual (${currentBalance.toStringAsFixed(2)} Bs.) cubre menos de un mes de gastos. Construye un fondo de emergencia.',
      );
    } else if (currentBalance >= predictedExpenses * 3) {
      recommendations.add(
        '✅ Excelente fondo de emergencia (${currentBalance.toStringAsFixed(2)} Bs.). Considera invertir el excedente de ${(currentBalance - predictedExpenses * 3).toStringAsFixed(2)} Bs.',
      );
    }

    // Recomendación basada en el balance proyectado
    if (projectedBalance < currentBalance) {
      recommendations.add(
        '📉 Tu balance proyectado (${projectedBalance.toStringAsFixed(2)} Bs.) será menor al actual. Revisa tus gastos proyectados.',
      );
    } else if (projectedBalance > currentBalance * 1.1) {
      recommendations.add(
        '📈 Tu balance proyectado crecerá significativamente. Considera estrategias de inversión.',
      );
    }

    // Recomendaciones por categoría
    final totalExpenses = categoryPredictions.values.fold(0.0, (a, b) => a + b);

    categoryPredictions.forEach((category, amount) {
      final percentage = (amount / totalExpenses) * 100;

      switch (category) {
        case TransactionCategory.food:
          if (percentage > 40) {
            recommendations.add(
              'Tus gastos en comida representan ${percentage.toStringAsFixed(1)}% del total. Considera planificar menús para reducir costos.',
            );
          }
          break;
        case TransactionCategory.transport:
          if (percentage > 20) {
            recommendations.add(
              'Los gastos de transporte son altos (${percentage.toStringAsFixed(1)}%). Evalúa opciones más económicas.',
            );
          }
          break;
        case TransactionCategory.utilities:
          if (percentage > 15) {
            recommendations.add(
              'Los servicios representan ${percentage.toStringAsFixed(1)}% de tus gastos. Considera medidas de ahorro energético.',
            );
          }
          break;
        default:
          break;
      }
    });

    // Recomendación de inversión bancaria
    if (savingsRate > 0.15) {
      recommendations.add(
        'Con tu capacidad de ahorro, podrías considerar un depósito a plazo fijo en bancos bolivianos para generar intereses.',
      );
    }

    return recommendations;
  }

  Map<TransactionCategory, double> _calculateCategoryStatistics(
    List<TransactionModel> transactions,
  ) {
    final categoryTotals = <TransactionCategory, double>{};

    for (final transaction in transactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      categoryTotals[transaction.category] =
          (categoryTotals[transaction.category] ?? 0) + transaction.amount;
    }

    return categoryTotals;
  }

  Map<String, double> _calculateMonthlyTrends(
    List<TransactionModel> transactions,
  ) {
    final monthlyTotals = <String, double>{};

    for (final transaction in transactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      final monthKey =
          '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}';
      monthlyTotals[monthKey] =
          (monthlyTotals[monthKey] ?? 0) + transaction.amount;
    }

    return Map.fromEntries(
      monthlyTotals.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  List<String> _detectIrregularSpending(List<TransactionModel> transactions) {
    final insights = <String>[];

    // Detectar gastos inusualmente altos
    final expenses = transactions
        .where((t) => t.type == TransactionType.expense)
        .map((t) => t.amount)
        .toList();

    if (expenses.isNotEmpty) {
      final mean = _calculateAverage(expenses);
      final threshold = mean * 2; // Gastos 2x el promedio

      final highExpenses = transactions
          .where(
            (t) => t.type == TransactionType.expense && t.amount > threshold,
          )
          .toList();

      if (highExpenses.isNotEmpty) {
        insights.add(
          'Detectamos ${highExpenses.length} gasto(s) inusualmente alto(s) en el período analizado.',
        );
      }
    }

    return insights;
  }

  double _calculateFinancialHealthScore(List<TransactionModel> transactions) {
    double score = 50.0; // Base score

    final incomes = transactions
        .where((t) => t.type == TransactionType.income)
        .toList();
    final expenses = transactions
        .where((t) => t.type == TransactionType.expense)
        .toList();

    if (incomes.isEmpty || expenses.isEmpty) return score;

    final totalIncome = incomes.fold(0.0, (sum, t) => sum + t.amount);
    final totalExpenses = expenses.fold(0.0, (sum, t) => sum + t.amount);

    // Factor 1: Ratio de ahorro
    final savingsRate = (totalIncome - totalExpenses) / totalIncome;
    if (savingsRate > 0.2)
      score += 25;
    else if (savingsRate > 0.1)
      score += 15;
    else if (savingsRate > 0)
      score += 5;
    else
      score -= 20; // Déficit

    // Factor 2: Consistencia en gastos
    final monthlyExpenses = _calculateMonthlyTrends(
      transactions,
    ).values.toList();
    if (monthlyExpenses.length >= 3) {
      final mean = _calculateAverage(monthlyExpenses);
      final variance =
          monthlyExpenses.fold(
            0.0,
            (sum, value) => sum + pow(value - mean, 2),
          ) /
          monthlyExpenses.length;
      final cv = sqrt(variance) / mean;

      if (cv < 0.3)
        score += 15; // Gastos consistentes
      else if (cv > 0.7)
        score -= 10; // Gastos muy variables
    }

    // Factor 3: Diversificación de gastos
    final categoryCount = _calculateCategoryStatistics(
      transactions,
    ).keys.length;
    if (categoryCount >= 3) score += 10;

    return max(0, min(100, score));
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

  FinancialPrediction _generateBasicPrediction(
    String userId,
    DateTime targetDate,
  ) {
    return FinancialPrediction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      predictionDate: targetDate,
      predictedIncome: 0.0,
      predictedExpenses: 0.0,
      predictedSavings: 0.0,
      currentBalance: 0.0,
      projectedBalance: 0.0,
      categoryPredictions: {},
      confidenceScore: 0.1,
      recommendations: [
        'Necesitas más datos históricos para generar predicciones precisas.',
      ],
      createdAt: DateTime.now(),
    );
  }

  FinancialAnalysis _generateBasicAnalysis(String userId) {
    return FinancialAnalysis(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      analysisType: AnalysisType.spending_pattern,
      analysisData: {'message': 'Sin datos suficientes'},
      insights: ['Agrega más transacciones para obtener análisis detallados.'],
      score: 50.0,
      analysisDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }
}
