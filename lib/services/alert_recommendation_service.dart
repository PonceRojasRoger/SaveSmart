import '../models/transaction_model.dart';
import '../models/financial_prediction_model.dart';
import 'transaction_service.dart';
import 'financial_ai_service.dart';
import 'monthly_totals_service.dart';

enum AlertType {
  info,
  warning,
  danger,
  success,
}

class AlertRecommendation {
  final String id;
  final String title;
  final String message;
  final String recommendation;
  final AlertType type;
  final DateTime createdAt;

  AlertRecommendation({
    required this.id,
    required this.title,
    required this.message,
    required this.recommendation,
    required this.type,
    required this.createdAt,
  });
}

class AlertRecommendationService {
  final TransactionService _transactionService = TransactionService();
  final FinancialAIService _aiService = FinancialAIService();
  final MonthlyTotalsService _totalsService = MonthlyTotalsService();

  Future<List<AlertRecommendation>> getUserRecommendations(String userId) async {
    final List<AlertRecommendation> alerts = [];

    try {
      // Obtener transacciones del usuario
      final transactions = await _transactionService.getUserTransactionsList(userId);
      
      if (transactions.isEmpty) {
        alerts.add(AlertRecommendation(
          id: 'no_data',
          title: '¡Bienvenido!',
          message: 'Aún no tienes transacciones registradas.',
          recommendation: 'Comienza registrando tus ingresos y gastos para recibir recomendaciones personalizadas.',
          type: AlertType.info,
          createdAt: DateTime.now(),
        ));
        return alerts;
      }

      // Analizar gastos del mes actual
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final currentMonthTransactions = transactions.where((t) => t.date.isAfter(startOfMonth)).toList();
      
      final monthlyIncome = currentMonthTransactions
          .where((t) => t.type == TransactionType.income)
          .fold(0.0, (sum, t) => sum + t.amount);
      
      final monthlyExpenses = currentMonthTransactions
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);

      // Alerta 1: Gastos excesivos
      if (monthlyExpenses > monthlyIncome && monthlyIncome > 0) {
        final deficit = monthlyExpenses - monthlyIncome;
        alerts.add(AlertRecommendation(
          id: 'expense_warning',
          title: '⚠️ Gastos superan ingresos',
          message: 'Este mes has gastado ${deficit.toStringAsFixed(2)} Bs. más de lo que has ingresado.',
          recommendation: 'Revisa tus gastos en la categoría de mayor consumo y considera reducir gastos no esenciales.',
          type: AlertType.danger,
          createdAt: DateTime.now(),
        ));
      }

      // Alerta 2: Sin ahorros
      if (monthlyExpenses < monthlyIncome && monthlyIncome > 0) {
        final savings = monthlyIncome - monthlyExpenses;
        final savingsPercentage = (savings / monthlyIncome) * 100;
        
        if (savingsPercentage < 10) {
          alerts.add(AlertRecommendation(
            id: 'low_savings',
            title: '💡 Ahorro bajo detectado',
            message: 'Estás ahorrando solo ${savingsPercentage.toStringAsFixed(1)}% de tus ingresos.',
            recommendation: 'Intenta ahorrar al menos el 10-20% de tus ingresos. Considera crear un fondo de emergencia.',
            type: AlertType.warning,
            createdAt: DateTime.now(),
          ));
        } else {
          alerts.add(AlertRecommendation(
            id: 'good_savings',
            title: '✅ Excelente gestión',
            message: 'Estás ahorrando ${savingsPercentage.toStringAsFixed(1)}% de tus ingresos mensuales.',
            recommendation: '¡Mantén este buen hábito! Considera invertir parte de tus ahorros para hacerlos crecer.',
            type: AlertType.success,
            createdAt: DateTime.now(),
          ));
        }
      }

      // Alerta 3: Categorías con gastos altos
      final categoryExpenses = <String, double>{};
      currentMonthTransactions
          .where((t) => t.type == TransactionType.expense)
          .forEach((t) {
        final categoryName = _getCategoryName(t.category);
        categoryExpenses[categoryName] = (categoryExpenses[categoryName] ?? 0) + t.amount;
      });

      if (categoryExpenses.isNotEmpty && monthlyIncome > 0) {
        final topCategory = categoryExpenses.entries.reduce(
          (a, b) => a.value > b.value ? a : b,
        );
        
        final categoryPercentage = (topCategory.value / monthlyIncome) * 100;
        
        if (categoryPercentage > 40) {
          alerts.add(AlertRecommendation(
            id: 'high_category_spending',
            title: '📊 Atención: Gasto alto en categoría',
            message: 'Estás gastando ${categoryPercentage.toStringAsFixed(1)}% de tus ingresos en "${topCategory.key}".',
            recommendation: 'Revisa tus gastos en esta categoría y busca oportunidades de optimización.',
            type: AlertType.warning,
            createdAt: DateTime.now(),
          ));
        }
      }

      // Alerta 4: Análisis de predicción del próximo mes
      try {
        final prediction = await _aiService.generateFinancialPrediction(
          userId: userId,
          historicalTransactions: transactions,
          targetDate: DateTime.now().add(const Duration(days: 30)),
        );

        if (prediction.predictedSavings < 0) {
          alerts.add(AlertRecommendation(
            id: 'negative_projection',
            title: '📉 Proyección negativa',
            message: 'Según tus patrones de gasto, el próximo mes podrías tener gastos mayores a ingresos.',
            recommendation: 'Considera ajustar tus gastos ahora para evitar problemas financieros futuros.',
            type: AlertType.danger,
            createdAt: DateTime.now(),
          ));
        }

        if (prediction.currentBalance < 0) {
          alerts.add(AlertRecommendation(
            id: 'negative_balance',
            title: '🔴 Balance negativo',
            message: 'Tu balance actual es negativo. Esto puede generar problemas financieros.',
            recommendation: 'Prioriza pagar deudas y evitar gastos innecesarios hasta recuperar un balance positivo.',
            type: AlertType.danger,
            createdAt: DateTime.now(),
          ));
        }

        if (prediction.currentBalance > 0 && prediction.currentBalance < 1000) {
          alerts.add(AlertRecommendation(
            id: 'low_emergency_fund',
            title: '💰 Fondo de emergencia bajo',
            message: 'Tu balance actual es ${prediction.currentBalance.toStringAsFixed(2)} Bs.',
            recommendation: 'Intenta acumular al menos 3-6 meses de gastos como fondo de emergencia para mayor seguridad financiera.',
            type: AlertType.info,
            createdAt: DateTime.now(),
          ));
        }
      } catch (e) {
        // Si falla la predicción, no agregamos esta alerta
      }

      // Alerta 5: Transacciones recientes
      final recentTransactions = transactions
          .where((t) => t.date.isAfter(DateTime.now().subtract(const Duration(days: 7))))
          .length;
      
      if (recentTransactions == 0 && transactions.isNotEmpty) {
        alerts.add(AlertRecommendation(
          id: 'inactivity',
          title: '📝 Registro de actividad',
          message: 'No has registrado transacciones en la última semana.',
          recommendation: 'Mantén tus registros actualizados para obtener análisis y recomendaciones más precisos.',
          type: AlertType.info,
          createdAt: DateTime.now(),
        ));
      }

      // Alerta 6: Variabilidad en ingresos
      final last3MonthsIncome = <double>[];
      for (int i = 0; i < 3; i++) {
        final monthStart = DateTime(now.year, now.month - i, 1);
        final monthEnd = DateTime(now.year, now.month - i + 1, 1);
        final monthTransactions = transactions.where(
          (t) => t.date.isAfter(monthStart) && t.date.isBefore(monthEnd) && t.type == TransactionType.income,
        );
        final monthTotal = monthTransactions.fold(0.0, (sum, t) => sum + t.amount);
        if (monthTotal > 0) last3MonthsIncome.add(monthTotal);
      }

      if (last3MonthsIncome.length >= 3) {
        final avg = last3MonthsIncome.reduce((a, b) => a + b) / last3MonthsIncome.length;
        final variance = last3MonthsIncome.map((x) => (x - avg).abs()).reduce((a, b) => a + b) / last3MonthsIncome.length;
        final coefficient = avg > 0 ? (variance / avg) * 100 : 0;
        
        if (coefficient > 30) {
          alerts.add(AlertRecommendation(
            id: 'income_volatility',
            title: '📈 Variabilidad en ingresos',
            message: 'Tus ingresos muestran variabilidad significativa entre meses.',
            recommendation: 'Considera crear un presupuesto conservador basado en tus ingresos mínimos para mayor estabilidad.',
            type: AlertType.warning,
            createdAt: DateTime.now(),
          ));
        }
      }

    } catch (e) {
      // Si hay error, retornar lista vacía
    }

    // Ordenar alertas por prioridad (danger > warning > info > success)
    alerts.sort((a, b) {
      final priority = {
        AlertType.danger: 0,
        AlertType.warning: 1,
        AlertType.info: 2,
        AlertType.success: 3,
      };
      return priority[a.type]!.compareTo(priority[b.type]!);
    });

    return alerts;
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
}

