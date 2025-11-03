import 'transaction_model.dart';

class FinancialPrediction {
  final String id;
  final String userId;
  final DateTime predictionDate;
  final double predictedIncome;
  final double predictedExpenses;
  final double predictedSavings;
  final double currentBalance; // Balance total actual
  final double projectedBalance; // Balance proyectado para el próximo mes
  final Map<TransactionCategory, double> categoryPredictions;
  final double confidenceScore;
  final List<String> recommendations;
  final DateTime createdAt;

  FinancialPrediction({
    required this.id,
    required this.userId,
    required this.predictionDate,
    required this.predictedIncome,
    required this.predictedExpenses,
    required this.predictedSavings,
    required this.currentBalance,
    required this.projectedBalance,
    required this.categoryPredictions,
    required this.confidenceScore,
    required this.recommendations,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'predictionDate': predictionDate.toIso8601String(),
      'predictedIncome': predictedIncome,
      'predictedExpenses': predictedExpenses,
      'predictedSavings': predictedSavings,
      'currentBalance': currentBalance,
      'projectedBalance': projectedBalance,
      'categoryPredictions': categoryPredictions.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'confidenceScore': confidenceScore,
      'recommendations': recommendations,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FinancialPrediction.fromMap(Map<String, dynamic> map) {
    return FinancialPrediction(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      predictionDate: DateTime.parse(map['predictionDate']),
      predictedIncome: map['predictedIncome']?.toDouble() ?? 0.0,
      predictedExpenses: map['predictedExpenses']?.toDouble() ?? 0.0,
      predictedSavings: map['predictedSavings']?.toDouble() ?? 0.0,
      currentBalance: map['currentBalance']?.toDouble() ?? 0.0,
      projectedBalance: map['projectedBalance']?.toDouble() ?? 0.0,
      categoryPredictions: Map<TransactionCategory, double>.from(
        (map['categoryPredictions'] as Map).map(
          (key, value) => MapEntry(
            TransactionCategory.values.firstWhere(
              (e) => e.name == key,
              orElse: () => TransactionCategory.other,
            ),
            value.toDouble(),
          ),
        ),
      ),
      confidenceScore: map['confidenceScore']?.toDouble() ?? 0.0,
      recommendations: List<String>.from(map['recommendations'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

// Enum para tipos de análisis de IA
enum AnalysisType {
  spending_pattern, // Análisis de patrones de gasto
  income_prediction, // Predicción de ingresos
  expense_forecast, // Pronóstico de gastos
  savings_goal, // Meta de ahorro
  investment_advice, // Consejo de inversión
}

class FinancialAnalysis {
  final String id;
  final String userId;
  final AnalysisType analysisType;
  final Map<String, dynamic> analysisData;
  final List<String> insights;
  final double score;
  final DateTime analysisDate;
  final DateTime createdAt;

  FinancialAnalysis({
    required this.id,
    required this.userId,
    required this.analysisType,
    required this.analysisData,
    required this.insights,
    required this.score,
    required this.analysisDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'analysisType': analysisType.name,
      'analysisData': analysisData,
      'insights': insights,
      'score': score,
      'analysisDate': analysisDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FinancialAnalysis.fromMap(Map<String, dynamic> map) {
    return FinancialAnalysis(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      analysisType: AnalysisType.values.firstWhere(
        (e) => e.name == map['analysisType'],
        orElse: () => AnalysisType.spending_pattern,
      ),
      analysisData: Map<String, dynamic>.from(map['analysisData'] ?? {}),
      insights: List<String>.from(map['insights'] ?? []),
      score: map['score']?.toDouble() ?? 0.0,
      analysisDate: DateTime.parse(map['analysisDate']),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
