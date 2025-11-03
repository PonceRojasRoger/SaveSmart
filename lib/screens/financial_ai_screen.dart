import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/transaction_model.dart';
import '../models/financial_prediction_model.dart';
import '../models/bolivian_bank_model.dart';
import '../services/financial_ai_service.dart';
import '../services/bolivian_bank_service.dart';
import '../services/transaction_service.dart';
import '../services/auth_service.dart';
import '../constants/app_colors.dart';
import '../constants/text_styles.dart';

class FinancialAIScreen extends StatefulWidget {
  const FinancialAIScreen({super.key});

  @override
  State<FinancialAIScreen> createState() => _FinancialAIScreenState();
}

class _FinancialAIScreenState extends State<FinancialAIScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FinancialAIService _aiService = FinancialAIService();
  final BolivianBankService _bankService = BolivianBankService();
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();

  FinancialPrediction? _currentPrediction;
  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  bool _hasInternetConnection = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkInternetAndLoadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkInternetAndLoadData() async {
    setState(() => _isLoading = true);

    // Verificar conectividad
    final connectivityResult = await Connectivity().checkConnectivity();
    final hasConnection = !connectivityResult.contains(ConnectivityResult.none);

    setState(() {
      _hasInternetConnection = hasConnection;
    });

    if (!hasConnection) {
      setState(() => _isLoading = false);
      return;
    }

    await _loadFinancialData();
  }

  Future<void> _loadFinancialData() async {
    setState(() => _isLoading = true);

    try {
      // Obtener el usuario actual autenticado
      final user = _authService.currentUser;
      if (user == null) {
        debugPrint('❌ Usuario no autenticado');
        setState(() => _isLoading = false);
        return;
      }

      debugPrint('📊 Cargando predicción para usuario: ${user.uid}');

      // Cargar todas las transacciones del usuario para análisis completo
      _transactions = await _transactionService.getUserTransactionsList(
        user.uid,
      );
      debugPrint('✅ Transacciones encontradas: ${_transactions.length}');

      if (_transactions.isNotEmpty) {
        debugPrint(
          '📈 Generando predicción con ${_transactions.length} transacciones...',
        );

        // Usar TODAS las transacciones para generar predicción del próximo mes
        _currentPrediction = await _aiService.generateFinancialPrediction(
          userId: user.uid,
          historicalTransactions: _transactions,
          targetDate: DateTime.now().add(const Duration(days: 30)),
        );

        if (_currentPrediction != null) {
          debugPrint('✅ Predicción generada exitosamente');
          debugPrint(
            '   - Ingresos proyectados: ${_currentPrediction!.predictedIncome.toStringAsFixed(2)} Bs.',
          );
          debugPrint(
            '   - Gastos proyectados: ${_currentPrediction!.predictedExpenses.toStringAsFixed(2)} Bs.',
          );
          debugPrint(
            '   - Balance actual: ${_currentPrediction!.currentBalance.toStringAsFixed(2)} Bs.',
          );
          debugPrint(
            '   - Balance proyectado: ${_currentPrediction!.projectedBalance.toStringAsFixed(2)} Bs.',
          );
        } else {
          debugPrint('⚠️ La predicción es null después de generarla');
        }
      } else {
        debugPrint('⚠️ No hay transacciones disponibles para análisis');
      }

      // Inicializar datos bancarios
      _bankService.initializeBankData();
    } catch (e, stackTrace) {
      debugPrint('❌ Error loading financial data: $e');
      debugPrint('Stack trace: $stackTrace');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Análisis Financiero IA'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.auto_graph), text: 'Predicción Mensual'),
            Tab(icon: Icon(Icons.account_balance), text: 'Bancos y Depósitos'),
          ],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [_buildPredictionsTab(), _buildBanksAndDepositsTab()],
            ),
    );
  }

  Widget _buildPredictionsTab() {
    // Verificar conexión a internet
    if (!_hasInternetConnection) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
              const SizedBox(height: 24),
              const Text(
                'Necesitas conexión a internet',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'El análisis financiero requiere conexión a internet para funcionar correctamente.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _checkInternetAndLoadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Si no hay predicción
    if (_currentPrediction == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.analytics_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'No hay suficientes datos para generar predicciones',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Transacciones encontradas: ${_transactions.length}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _checkInternetAndLoadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Recargar'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título principal
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_graph,
                    size: 32,
                    color: AppColors.primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Análisis Financiero del Próximo Mes',
                          style: TextStyles.headingStyle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Basado en ${_transactions.length} transacciones',
                          style: TextStyles.captionStyle.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 1. INGRESOS Y GASTOS ESTIMADOS
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.analytics,
                        color: AppColors.primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Proyección Mensual',
                        style: TextStyles.headingStyle.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPredictionCard(
                          'Ingreso Estimado',
                          _currentPrediction!.predictedIncome,
                          Icons.arrow_circle_up,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPredictionCard(
                          'Gasto Estimado',
                          _currentPrediction!.predictedExpenses,
                          Icons.arrow_circle_down,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 2. BALANCES
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet,
                        color: AppColors.primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Estado Financiero',
                        style: TextStyles.headingStyle.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPredictionCard(
                          'Balance Actual',
                          _currentPrediction!.currentBalance,
                          Icons.account_balance_wallet,
                          _currentPrediction!.currentBalance >= 0
                              ? Colors.blue
                              : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPredictionCard(
                          'Balance Proyectado',
                          _currentPrediction!.projectedBalance,
                          Icons.trending_up,
                          _currentPrediction!.projectedBalance >=
                                  _currentPrediction!.currentBalance
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 3. AHORRO LOGRADO
          Card(
            elevation: 2,
            color: _currentPrediction!.predictedSavings >= 0
                ? Colors.green.shade50
                : Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.savings,
                        color: _currentPrediction!.predictedSavings >= 0
                            ? Colors.green
                            : Colors.red,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ahorro Logrado por Mes',
                        style: TextStyles.headingStyle.copyWith(
                          fontSize: 18,
                          color: _currentPrediction!.predictedSavings >= 0
                              ? Colors.green.shade900
                              : Colors.red.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          '${_currentPrediction!.predictedSavings.toStringAsFixed(2)} Bs.',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: _currentPrediction!.predictedSavings >= 0
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _currentPrediction!.predictedSavings >= 0
                              ? '¡Excelente! Estás ahorrando'
                              : 'Cuidado: Gastos mayores a ingresos',
                          style: TextStyle(
                            fontSize: 14,
                            color: _currentPrediction!.predictedSavings >= 0
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // CONFIANZA DEL ANÁLISIS
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nivel de Confianza del Análisis',
                    style: TextStyles.bodyStyle.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: _currentPrediction!.confidenceScore,
                    backgroundColor: Colors.grey[300],
                    minHeight: 8,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getConfidenceColor(_currentPrediction!.confidenceScore),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(_currentPrediction!.confidenceScore * 100).toStringAsFixed(1)}% de precisión',
                        style: TextStyles.captionStyle,
                      ),
                      Text(
                        _getConfidenceLabel(
                          _currentPrediction!.confidenceScore,
                        ),
                        style: TextStyles.captionStyle.copyWith(
                          color: _getConfidenceColor(
                            _currentPrediction!.confidenceScore,
                          ),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Predicciones por categoría
          if (_currentPrediction!.categoryPredictions.isNotEmpty) ...[
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.pie_chart,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Gastos Proyectados por Categoría',
                          style: TextStyles.headingStyle.copyWith(fontSize: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: _buildPieChartSections(),
                          centerSpaceRadius: 40,
                          sectionsSpace: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Recomendaciones
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lightbulb, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                        'Recomendaciones de IA',
                        style: TextStyles.headingStyle.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._currentPrediction!.recommendations.map(
                    (recommendation) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              recommendation,
                              style: TextStyles.bodyStyle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanksAndDepositsTab() {
    // Verificar conexión a internet
    if (!_hasInternetConnection) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 80,
                color: Colors.grey,
              ),
              const SizedBox(height: 24),
              const Text(
                'Necesitas conexión a internet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'La información de bancos y depósitos requiere conexión a internet para funcionar correctamente.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _checkInternetAndLoadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final banks = _bankService.getAllBanks();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: banks.length,
      itemBuilder: (context, index) {
        final bank = banks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text(bank.name, style: TextStyles.headingStyle),
            subtitle: Text(bank.shortName),
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryColor,
              child: Text(
                bank.shortName.substring(0, 2),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tasas de Depósito:', style: TextStyles.headingStyle),
                    const SizedBox(height: 8),
                    ...bank.depositRates.entries.map(
                      (entry) => _buildRateRow(
                        _getDepositTypeName(entry.key),
                        '${entry.value.averageRate.toStringAsFixed(2)}%',
                        'Monto: ${entry.value.minAmount.toStringAsFixed(0)} - ${entry.value.maxAmount.toStringAsFixed(0)} Bs.',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(),
                    const SizedBox(height: 16),
                    Text(
                      'Simulador de Depósitos',
                      style: TextStyles.headingStyle,
                    ),
                    const SizedBox(height: 16),
                    _buildBankDepositSimulator(bank),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPredictionCard(
    String title,
    double value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(title, style: TextStyles.captionStyle),
          const SizedBox(height: 4),
          Text(
            '${value.toStringAsFixed(2)} Bs.',
            style: TextStyles.headingStyle.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
    ];

    int colorIndex = 0;
    return _currentPrediction!.categoryPredictions.entries.map((entry) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;

      return PieChartSectionData(
        value: entry.value,
        title: '${entry.value.toStringAsFixed(0)}',
        color: color,
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildRateRow(String type, String rate, String details) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type, style: TextStyles.bodyStyle),
                Text(details, style: TextStyles.captionStyle),
              ],
            ),
          ),
          Text(
            rate,
            style: TextStyles.bodyStyle.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildBankDepositSimulator(BolivianBank bank) {
    return _BankDepositSimulator(bank: bank);
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    return Colors.red;
  }

  String _getConfidenceLabel(double confidence) {
    if (confidence >= 0.8) return 'Alta';
    if (confidence >= 0.6) return 'Media';
    return 'Baja';
  }

  String _getDepositTypeName(DepositType type) {
    switch (type) {
      case DepositType.savings:
        return 'Caja de Ahorro';
      case DepositType.current:
        return 'Cuenta Corriente';
      case DepositType.fixedTerm:
        return 'Plazo Fijo';
    }
  }
}

// Widget separado para el simulador de depósitos con estado propio
class _BankDepositSimulator extends StatefulWidget {
  final BolivianBank bank;

  const _BankDepositSimulator({required this.bank});

  @override
  State<_BankDepositSimulator> createState() => _BankDepositSimulatorState();
}

class _BankDepositSimulatorState extends State<_BankDepositSimulator> {
  late TextEditingController _amountController;
  double depositAmount = 1000;
  int months = 12;
  DepositType selectedType = DepositType.savings;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: depositAmount.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calcular interés ganado
    final rate = widget.bank.depositRates[selectedType]?.averageRate ?? 0.0;
    final interest = (depositAmount * rate * months) / (100 * 12);
    final total = depositAmount + interest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tipo de Depósito:',
          style: TextStyles.bodyStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButton<DepositType>(
          value: selectedType,
          isExpanded: true,
          items: widget.bank.depositRates.keys.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text(_getDepositTypeName(type)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                selectedType = value;
              });
            }
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Monto a Depositar:',
          style: TextStyles.bodyStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _amountController,
          decoration: const InputDecoration(
            hintText: 'Monto en Bs.',
            border: OutlineInputBorder(),
            suffixText: 'Bs.',
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            setState(() {
              depositAmount = double.tryParse(value) ?? depositAmount;
            });
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Plazo (meses):',
          style: TextStyles.bodyStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Slider(
          value: months.toDouble(),
          min: 1,
          max: 60,
          divisions: 59,
          label: '$months meses',
          onChanged: (value) {
            setState(() {
              months = value.toInt();
            });
          },
        ),
        Text('$months meses', style: TextStyles.bodyStyle),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 16),
        Text('Resultados:', style: TextStyles.headingStyle),
        const SizedBox(height: 8),
        _buildResultRow('Tasa de Interés:', '${rate.toStringAsFixed(2)}%'),
        _buildResultRow(
          'Interés Ganado:',
          '${interest.toStringAsFixed(2)} Bs.',
        ),
        _buildResultRow(
          'Total Final:',
          '${total.toStringAsFixed(2)} Bs.',
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyles.bodyStyle.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyles.bodyStyle.copyWith(
              fontWeight: FontWeight.bold,
              color: isTotal ? AppColors.primaryColor : null,
              fontSize: isTotal ? 18 : 14,
            ),
          ),
        ],
      ),
    );
  }

  String _getDepositTypeName(DepositType type) {
    switch (type) {
      case DepositType.savings:
        return 'Caja de Ahorro';
      case DepositType.current:
        return 'Cuenta Corriente';
      case DepositType.fixedTerm:
        return 'Plazo Fijo';
    }
  }
}
