import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/monthly_totals_model.dart';
import '../models/transaction_model.dart';
import '../services/monthly_totals_service.dart';
import '../services/auth_service.dart';
import '../services/transaction_service.dart';
import '../constants/app_colors.dart';
import '../constants/text_styles.dart';
import 'package:intl/intl.dart';

class MonthlyTotalsScreen extends StatefulWidget {
  const MonthlyTotalsScreen({super.key});

  @override
  State<MonthlyTotalsScreen> createState() => _MonthlyTotalsScreenState();
}

class _MonthlyTotalsScreenState extends State<MonthlyTotalsScreen>
    with SingleTickerProviderStateMixin {
  final MonthlyTotalsService _totalsService = MonthlyTotalsService();
  final AuthService _authService = AuthService();
  final TransactionService _transactionService = TransactionService();

  List<MonthlyTotals> _monthlyTotals = [];
  YearlyTotals? _yearlyTotals;
  bool _isLoading = true;
  String _loadingMessage = 'Cargando datos...';
  int _selectedYear = DateTime.now().year;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDataSimple();
  }

  Future<void> _loadDataSimple() async {
    setState(() {
      _isLoading = true;
      _loadingMessage = 'Cargando datos...';
    });

    try {
      final user = _authService.currentUser;
      if (user == null) {
        debugPrint('❌ Usuario no autenticado');
        setState(() {
          _isLoading = false;
          _monthlyTotals = [];
          _yearlyTotals = null;
        });
        return;
      }

      debugPrint('📊 Cargando datos para usuario: ${user.uid}');

      // 1. Obtener todas las transacciones directamente
      setState(() => _loadingMessage = 'Obteniendo transacciones...');
      final allTransactions = await _transactionService.getUserTransactionsList(
        user.uid,
      );
      debugPrint('✅ Transacciones encontradas: ${allTransactions.length}');

      // 2. Si no hay transacciones, crear algunas de ejemplo
      List<TransactionModel> transactionsToProcess = allTransactions;
      if (allTransactions.isEmpty) {
        setState(() => _loadingMessage = 'Creando datos de ejemplo...');
        await _createSimpleExampleData(user.uid);

        // Obtener las transacciones recién creadas
        transactionsToProcess = await _transactionService
            .getUserTransactionsList(user.uid);
        debugPrint(
          '✅ Datos de ejemplo creados: ${transactionsToProcess.length} transacciones',
        );
      }

      // 3. Calcular totales directamente desde las transacciones
      setState(() => _loadingMessage = 'Calculando totales...');

      // Verificar transacciones antes de calcular
      debugPrint(
        '📊 Transacciones a procesar: ${transactionsToProcess.length}',
      );
      for (var i = 0; i < transactionsToProcess.length && i < 5; i++) {
        final t = transactionsToProcess[i];
        debugPrint(
          '   Transacción $i: ${t.description} - ${t.amount} - ${t.type} - ${t.date}',
        );
      }

      _monthlyTotals = _calculateTotalsFromTransactions(
        transactionsToProcess,
        user.uid,
      );
      debugPrint(
        '✅ Totales mensuales calculados: ${_monthlyTotals.length} meses',
      );

      // Verificar que los totales se calcularon correctamente
      double totalIngresos = 0;
      double totalGastos = 0;
      for (var total in _monthlyTotals) {
        debugPrint(
          '📅 ${total.monthName} ${total.year}: Ingresos=${total.totalIncome}, Gastos=${total.totalExpenses}, Balance=${total.netAmount}, Transacciones=${total.transactionCount}',
        );
        totalIngresos += total.totalIncome;
        totalGastos += total.totalExpenses;
      }
      debugPrint(
        '📊 RESUMEN TOTAL: Ingresos=${totalIngresos}, Gastos=${totalGastos}, Balance=${totalIngresos - totalGastos}',
      );

      // 4. Crear totales anuales básicos
      if (_monthlyTotals.isNotEmpty) {
        final currentYear = DateTime.now().year;
        final yearlyData = _monthlyTotals
            .where((m) => m.year == currentYear)
            .toList();
        _yearlyTotals = YearlyTotals.fromMonthlyData(
          userId: user.uid,
          year: currentYear,
          monthlyData: yearlyData,
        );
        debugPrint('✅ Totales anuales calculados para $currentYear');
      } else {
        _yearlyTotals = null;
      }

      debugPrint('✅ Carga completada exitosamente');
    } catch (e, stackTrace) {
      debugPrint('❌ Error cargando datos: $e');
      debugPrint('Stack trace: $stackTrace');
      // Asegurar que los totales estén vacíos pero válidos
      setState(() {
        _monthlyTotals = [];
        _yearlyTotals = null;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Método simple para crear datos de ejemplo
  Future<void> _createSimpleExampleData(String userId) async {
    try {
      final now = DateTime.now();

      // Crear solo 2 meses de datos para ser más rápido
      for (int monthBack = 0; monthBack < 2; monthBack++) {
        final targetDate = DateTime(now.year, now.month - monthBack, 1);

        // 1 ingreso por mes
        await _transactionService.addTransaction(
          TransactionModel(
            id: 'income_${targetDate.year}_${targetDate.month}',
            userId: userId,
            amount: 5000.0,
            description: 'Salario ${targetDate.month}/${targetDate.year}',
            category: TransactionCategory.salary,
            type: TransactionType.income,
            date: DateTime(targetDate.year, targetDate.month, 5),
            createdAt: DateTime.now(),
          ),
        );

        // 3 gastos por mes
        final expenses = [
          {
            'amount': 1500.0,
            'desc': 'Comida y supermercado',
            'category': TransactionCategory.food,
          },
          {
            'amount': 800.0,
            'desc': 'Transporte y combustible',
            'category': TransactionCategory.transport,
          },
          {
            'amount': 600.0,
            'desc': 'Servicios básicos',
            'category': TransactionCategory.utilities,
          },
        ];

        for (int i = 0; i < expenses.length; i++) {
          final expense = expenses[i];
          await _transactionService.addTransaction(
            TransactionModel(
              id: 'expense_${targetDate.year}_${targetDate.month}_$i',
              userId: userId,
              amount: expense['amount'] as double,
              description: expense['desc'] as String,
              category: expense['category'] as TransactionCategory,
              type: TransactionType.expense,
              date: DateTime(targetDate.year, targetDate.month, 10 + (i * 5)),
              createdAt: DateTime.now(),
            ),
          );
        }
      }

      debugPrint('Datos de ejemplo creados: 2 meses, 8 transacciones total');
    } catch (e) {
      debugPrint('Error creando datos de ejemplo: $e');
    }
  }

  // Calcular totales directamente desde transacciones
  List<MonthlyTotals> _calculateTotalsFromTransactions(
    List<TransactionModel> transactions,
    String userId,
  ) {
    try {
      if (transactions.isEmpty) {
        debugPrint('⚠️ No hay transacciones para calcular totales');
        return [];
      }

      debugPrint(
        '🔢 Iniciando cálculo con ${transactions.length} transacciones',
      );

      final Map<String, List<TransactionModel>> transactionsByMonth = {};
      double totalIngresosVerificacion = 0;
      double totalGastosVerificacion = 0;

      // Agrupar transacciones por mes
      for (var i = 0; i < transactions.length; i++) {
        final transaction = transactions[i];

        // Validar que la transacción tenga una fecha válida
        if (transaction.date.year < 2000 || transaction.date.year > 2100) {
          debugPrint(
            '⚠️ Fecha inválida en transacción ${i}: ${transaction.id} - año: ${transaction.date.year}',
          );
          continue;
        }

        // Validar que el amount sea válido
        if (!transaction.amount.isFinite || transaction.amount < 0) {
          debugPrint(
            '⚠️ Amount inválido en transacción ${i}: ${transaction.id} - amount: ${transaction.amount}',
          );
          continue;
        }

        final monthKey = '${transaction.date.year}-${transaction.date.month}';
        transactionsByMonth[monthKey] ??= [];
        transactionsByMonth[monthKey]!.add(transaction);

        // Acumular para verificación
        if (transaction.type == TransactionType.income) {
          totalIngresosVerificacion += transaction.amount;
        } else {
          totalGastosVerificacion += transaction.amount;
        }
      }

      debugPrint(
        '📊 Transacciones agrupadas en ${transactionsByMonth.length} meses',
      );
      debugPrint(
        '🔍 Verificación: Total Ingresos=${totalIngresosVerificacion}, Total Gastos=${totalGastosVerificacion}',
      );

      // Crear totales mensuales
      final List<MonthlyTotals> monthlyTotals = [];
      double totalIngresosMensuales = 0;
      double totalGastosMensuales = 0;

      for (final entry in transactionsByMonth.entries) {
        try {
          final parts = entry.key.split('-');
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);

          debugPrint(
            '📅 Calculando totales para $month/$year con ${entry.value.length} transacciones',
          );

          // Verificar transacciones del mes
          double ingresosMes = 0;
          double gastosMes = 0;
          for (var t in entry.value) {
            if (t.type == TransactionType.income) {
              ingresosMes += t.amount;
            } else {
              gastosMes += t.amount;
            }
          }
          debugPrint(
            '   Verificación mes: Ingresos=$ingresosMes, Gastos=$gastosMes',
          );

          final monthlyTotal = MonthlyTotals.fromTransactions(
            userId: userId,
            year: year,
            month: month,
            transactions: entry.value,
          );

          // Validar que los totales sean válidos
          if (monthlyTotal.totalIncome.isFinite &&
              monthlyTotal.totalExpenses.isFinite) {
            monthlyTotals.add(monthlyTotal);
            totalIngresosMensuales += monthlyTotal.totalIncome;
            totalGastosMensuales += monthlyTotal.totalExpenses;
            debugPrint(
              '✅ ${monthlyTotal.monthName} $year: Ingresos=${monthlyTotal.totalIncome}, Gastos=${monthlyTotal.totalExpenses}, Transacciones=${monthlyTotal.transactionCount}',
            );
          } else {
            debugPrint(
              '⚠️ Total inválido para $month/$year: Income=${monthlyTotal.totalIncome}, Expenses=${monthlyTotal.totalExpenses}',
            );
          }
        } catch (e, stackTrace) {
          debugPrint('❌ Error calculando total para ${entry.key}: $e');
          debugPrint('   Stack trace: $stackTrace');
        }
      }

      debugPrint(
        '📊 Resumen mensuales: Total Ingresos=${totalIngresosMensuales}, Total Gastos=${totalGastosMensuales}',
      );

      // Ordenar por fecha (más reciente primero)
      monthlyTotals.sort((a, b) {
        if (a.year != b.year) return b.year.compareTo(a.year);
        return b.month.compareTo(a.month);
      });

      debugPrint('✅ Total de meses calculados: ${monthlyTotals.length}');
      return monthlyTotals;
    } catch (e, stackTrace) {
      debugPrint('❌ Error en _calculateTotalsFromTransactions: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _changeYear(int year) async {
    setState(() {
      _selectedYear = year;
      _isLoading = true;
    });

    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Obtener todas las transacciones
        final allTransactions = await _transactionService.getUserTransactionsList(user.uid);
        
        // Filtrar por año seleccionado
        final transactionsForYear = allTransactions.where((t) => t.date.year == year).toList();
        
        if (transactionsForYear.isEmpty) {
          // No hay datos para este año
          setState(() {
            _monthlyTotals = [];
            _yearlyTotals = null;
          });
          debugPrint('No hay transacciones para el año $year');
        } else {
          // Calcular totales para el año seleccionado
          _monthlyTotals = _calculateTotalsFromTransactions(transactionsForYear, user.uid);
          
          if (_monthlyTotals.isNotEmpty) {
            _yearlyTotals = YearlyTotals.fromMonthlyData(
              userId: user.uid,
              year: year,
              monthlyData: _monthlyTotals,
            );
          } else {
            _yearlyTotals = null;
          }
          debugPrint('Cargados ${_monthlyTotals.length} meses para el año $year');
        }
      }
    } catch (e) {
      debugPrint('Error cambiando año: $e');
      setState(() {
        _monthlyTotals = [];
        _yearlyTotals = null;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Totales Acumulados'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadDataSimple(),
            tooltip: 'Recargar datos',
          ),
          PopupMenuButton<int>(
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today, size: 20),
                const SizedBox(width: 4),
                Text(
                  _selectedYear.toString(),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            tooltip: 'Cambiar año',
            onSelected: _changeYear,
            itemBuilder: (context) {
              final currentYear = DateTime.now().year;
              return List.generate(5, (index) {
                final year = currentYear - index;
                return PopupMenuItem(
                  value: year,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        year.toString(),
                        style: TextStyle(
                          fontWeight: year == _selectedYear ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (year == _selectedYear)
                        const Icon(Icons.check, color: Colors.green, size: 20),
                    ],
                  ),
                );
              });
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.timeline), text: 'Mensuales'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Comparación'),
            Tab(icon: Icon(Icons.pie_chart), text: 'Categorías'),
          ],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_loadingMessage),
                  const SizedBox(height: 8),
                  const Text(
                    'Esto puede tomar unos momentos la primera vez',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildMonthlyTab(),
                _buildComparisonTab(),
                _buildCategoriesTab(),
              ],
            ),
    );
  }

  Widget _buildMonthlyTab() {
    return RefreshIndicator(
      onRefresh: _loadDataSimple,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // RESUMEN GENERAL SIMPLE - Siempre mostrar aunque esté vacío
          _buildGeneralSummaryCard(),
          const SizedBox(height: 16),

          // Mensaje si no hay datos
          if (_monthlyTotals.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay datos disponibles',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Agrega transacciones para ver los totales mensuales',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Resumen anual
          if (_yearlyTotals != null && _monthlyTotals.isNotEmpty) ...[
            _buildYearSummaryCard(),
            const SizedBox(height: 16),
          ],

          // Gráfico de tendencias (solo si hay al menos 2 meses)
          if (_monthlyTotals.length >= 2) ...[
            _buildTrendsChart(),
            const SizedBox(height: 16),
          ],

          // Lista de meses
          if (_monthlyTotals.isNotEmpty)
            ..._monthlyTotals.map((monthTotal) => _buildMonthCard(monthTotal)),
        ],
      ),
    );
  }

  Widget _buildComparisonTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildComparisonCards(),
        const SizedBox(height: 16),
        _buildIncomeExpenseChart(),
      ],
    );
  }

  Widget _buildCategoriesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTopCategoriesChart(),
        const SizedBox(height: 16),
        _buildCategoryBreakdown(),
      ],
    );
  }

  Widget _buildYearSummaryCard() {
    final yearTotals = _yearlyTotals!;
    final savingsRate = yearTotals.totalIncomeYear > 0
        ? ((yearTotals.netAmountYear / yearTotals.totalIncomeYear) * 100)
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen $_selectedYear', style: TextStyles.headingStyle),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryMetric(
                    'Ingresos Totales',
                    yearTotals.totalIncomeYear,
                    Icons.trending_up,
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildSummaryMetric(
                    'Gastos Totales',
                    yearTotals.totalExpensesYear,
                    Icons.trending_down,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryMetric(
                    'Balance Neto',
                    yearTotals.netAmountYear,
                    Icons.account_balance_wallet,
                    yearTotals.netAmountYear >= 0 ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildSummaryMetric(
                    'Tasa Ahorro',
                    savingsRate,
                    Icons.savings,
                    _getSavingsRateColor(savingsRate),
                    isPercentage: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryMetric(
    String title,
    double value,
    IconData icon,
    Color color, {
    bool isPercentage = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyles.captionStyle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            isPercentage
                ? '${value.toStringAsFixed(1)}%'
                : 'Bs. ${NumberFormat('#,##0.00').format(value)}',
            style: TextStyles.bodyStyle.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsChart() {
    if (_monthlyTotals.length < 2) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Necesitas al menos 2 meses para mostrar tendencias'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tendencias Mensuales', style: TextStyles.headingStyle),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < _monthlyTotals.length) {
                            return Text(_monthlyTotals[index].month.toString());
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _buildIncomeSpots(),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                    LineChartBarData(
                      spots: _buildExpenseSpots(),
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Ingresos', Colors.green),
                const SizedBox(width: 16),
                _buildLegendItem('Gastos', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyles.captionStyle),
      ],
    );
  }

  Widget _buildMonthCard(MonthlyTotals monthTotal) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          '${monthTotal.monthName} ${monthTotal.year}',
          style: TextStyles.headingStyle,
        ),
        subtitle: Text(
          'Balance: Bs. ${NumberFormat('#,##0.00').format(monthTotal.netAmount)}',
          style: TextStyles.bodyStyle.copyWith(
            color: monthTotal.netAmount >= 0 ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: monthTotal.hasProfit ? Colors.green : Colors.red,
          child: Icon(
            monthTotal.hasProfit ? Icons.trending_up : Icons.trending_down,
            color: Colors.white,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow(
                  'Ingresos Totales',
                  monthTotal.totalIncome,
                  Colors.green,
                ),
                _buildDetailRow(
                  'Gastos Totales',
                  monthTotal.totalExpenses,
                  Colors.red,
                ),
                _buildDetailRow(
                  'Balance Neto',
                  monthTotal.netAmount,
                  monthTotal.netAmount >= 0 ? Colors.green : Colors.red,
                ),
                const Divider(),
                Text(
                  'Tasa de Ahorro: ${monthTotal.savingsRate.toStringAsFixed(1)}%',
                ),
                Text('Transacciones: ${monthTotal.transactionCount}'),

                // Mostrar categorías si existen
                if (monthTotal.expensesByCategory.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Gastos por Categoría:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...monthTotal.expensesByCategory.entries.map(
                    (entry) => _buildCategoryRow(entry.key, entry.value),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, double amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            'Bs. ${NumberFormat('#,##0.00').format(amount)}',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(TransactionCategory category, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('  • ${_getCategoryName(category)}'),
          Text('Bs. ${NumberFormat('#,##0.00').format(amount)}'),
        ],
      ),
    );
  }

  Widget _buildComparisonCards() {
    if (_monthlyTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay datos para comparar'),
        ),
      );
    }

    // Encontrar el mes con mayores gastos
    MonthlyTotals? highestExpenseMonth;
    MonthlyTotals? lowestExpenseMonth;
    double totalIncomeAll = 0;
    double totalExpensesAll = 0;

    for (final month in _monthlyTotals) {
      totalIncomeAll += month.totalIncome;
      totalExpensesAll += month.totalExpenses;

      if (highestExpenseMonth == null ||
          month.totalExpenses > highestExpenseMonth.totalExpenses) {
        highestExpenseMonth = month;
      }

      if (lowestExpenseMonth == null ||
          month.totalExpenses < lowestExpenseMonth.totalExpenses) {
        lowestExpenseMonth = month;
      }
    }

    return Column(
      children: [
        // Resumen general
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Resumen General', style: TextStyles.headingStyle),
                const SizedBox(height: 12),
                _buildSummaryRow(
                  'Total Ingresos',
                  totalIncomeAll,
                  Colors.green,
                ),
                _buildSummaryRow('Total Gastos', totalExpensesAll, Colors.red),
                _buildSummaryRow(
                  'Balance Total',
                  totalIncomeAll - totalExpensesAll,
                  totalIncomeAll - totalExpensesAll >= 0
                      ? Colors.green
                      : Colors.red,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Comparación de extremos
        Row(
          children: [
            Expanded(
              child: Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.trending_down, color: Colors.red[700], size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Mayor Gasto',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.red[900],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (highestExpenseMonth != null) ...[
                        Text(
                          '${highestExpenseMonth.monthName} ${highestExpenseMonth.year}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[800],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bs. ${NumberFormat('#,##0.00').format(highestExpenseMonth.totalExpenses)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.red[700],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.trending_up, color: Colors.green[700], size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Menor Gasto',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[900],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (lowestExpenseMonth != null) ...[
                        Text(
                          '${lowestExpenseMonth.monthName} ${lowestExpenseMonth.year}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[800],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bs. ${NumberFormat('#,##0.00').format(lowestExpenseMonth.totalExpenses)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.green[700],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIncomeExpenseChart() {
    if (_monthlyTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay datos para mostrar el gráfico'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tendencia Mensual', style: TextStyles.headingStyle),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            'Bs.${(value / 1000).toInt()}k',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < _monthlyTotals.length) {
                            final month = _monthlyTotals.reversed
                                .toList()[index];
                            return Text(
                              '${month.month}/${month.year.toString().substring(2)}',
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _buildIncomeSpots(),
                      isCurved: true,
                      color: Colors.green,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withOpacity(0.1),
                      ),
                    ),
                    LineChartBarData(
                      spots: _buildExpenseSpots(),
                      isCurved: true,
                      color: Colors.red,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.red.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Ingresos', Colors.green),
                const SizedBox(width: 20),
                _buildLegendItem('Gastos', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCategoriesChart() {
    if (_monthlyTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay datos para mostrar categorías'),
        ),
      );
    }

    // Calcular totales por categoría
    final Map<TransactionCategory, double> categoryTotals = {};

    for (final month in _monthlyTotals) {
      for (final entry in month.expensesByCategory.entries) {
        categoryTotals[entry.key] =
            (categoryTotals[entry.key] ?? 0) + entry.value;
      }
    }

    if (categoryTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay datos de categorías disponibles'),
        ),
      );
    }

    // Crear secciones del gráfico de torta
    final sections = categoryTotals.entries.map((entry) {
      final total = categoryTotals.values.fold(0.0, (a, b) => a + b);
      final percentage = (entry.value / total) * 100;

      return PieChartSectionData(
        color: _getCategoryColor(entry.key),
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gastos por Categoría', style: TextStyles.headingStyle),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: sections,
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: categoryTotals.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: _getCategoryColor(entry.key),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getCategoryName(entry.key),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Bs. ${NumberFormat('#,##0.00').format(entry.value)}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown() {
    if (_monthlyTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay datos para el desglose'),
        ),
      );
    }

    // Calcular totales y promedios por categoría
    final Map<TransactionCategory, List<double>> categoryData = {};

    for (final month in _monthlyTotals) {
      for (final entry in month.expensesByCategory.entries) {
        categoryData[entry.key] ??= [];
        categoryData[entry.key]!.add(entry.value);
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Análisis Detallado por Categoría',
              style: TextStyles.headingStyle,
            ),
            const SizedBox(height: 16),
            ...categoryData.entries.map((entry) {
              final values = entry.value;
              final total = values.fold(0.0, (a, b) => a + b);
              final average = values.isNotEmpty ? total / values.length : 0;
              final maxValue = values.isNotEmpty
                  ? values.reduce((a, b) => a > b ? a : b)
                  : 0;
              final minValue = values.isNotEmpty
                  ? values.reduce((a, b) => a < b ? a : b)
                  : 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: _getCategoryColor(entry.key),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _getCategoryName(entry.key),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total: Bs. ${NumberFormat('#,##0.00').format(total)}',
                                ),
                                Text(
                                  'Promedio: Bs. ${NumberFormat('#,##0.00').format(average)}',
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Máximo: Bs. ${NumberFormat('#,##0.00').format(maxValue)}',
                                ),
                                Text(
                                  'Mínimo: Bs. ${NumberFormat('#,##0.00').format(minValue)}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  List<FlSpot> _buildIncomeSpots() {
    return _monthlyTotals
        .asMap()
        .entries
        .map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.totalIncome);
        })
        .toList()
        .reversed
        .toList();
  }

  List<FlSpot> _buildExpenseSpots() {
    return _monthlyTotals
        .asMap()
        .entries
        .map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.totalExpenses);
        })
        .toList()
        .reversed
        .toList();
  }

  Color _getSavingsRateColor(double rate) {
    if (rate >= 20) return Colors.green;
    if (rate >= 10) return Colors.orange;
    return Colors.red;
  }

  Widget _buildSummaryRow(String label, double amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            'Bs. ${NumberFormat('#,##0.00').format(amount)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.salary:
        return Colors.green;
      case TransactionCategory.food:
        return Colors.orange;
      case TransactionCategory.transport:
        return Colors.blue;
      case TransactionCategory.utilities:
        return Colors.purple;
      case TransactionCategory.other:
        return Colors.grey;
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

  Widget _buildGeneralSummaryCard() {
    // Calcular totales generales de todos los meses
    double totalIncome = 0;
    double totalExpenses = 0;

    // Asegurar que los valores no sean null o NaN
    for (final month in _monthlyTotals) {
      final monthIncome = month.totalIncome;
      final monthExpenses = month.totalExpenses;

      if (monthIncome.isFinite && monthIncome >= 0) {
        totalIncome += monthIncome;
      }
      if (monthExpenses.isFinite && monthExpenses >= 0) {
        totalExpenses += monthExpenses;
      }
    }

    // Asegurar valores válidos
    if (!totalIncome.isFinite) totalIncome = 0;
    if (!totalExpenses.isFinite) totalExpenses = 0;

    final balance = totalIncome - totalExpenses;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: AppColors.primaryColor,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'RESUMEN TOTAL',
                  style: TextStyles.headingStyle.copyWith(fontSize: 20),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Total Ingresos
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.trending_up, color: Colors.green[700], size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Ingresos',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Bs. ${NumberFormat('#,##0.00').format(totalIncome)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Total Gastos
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.trending_down, color: Colors.red[700], size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Gastos',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Bs. ${NumberFormat('#,##0.00').format(totalExpenses)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Balance Final
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: balance >= 0 ? Colors.blue[50] : Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: balance >= 0 ? Colors.blue[200]! : Colors.orange[200]!,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    balance >= 0 ? Icons.savings : Icons.warning,
                    color: balance >= 0 ? Colors.blue[700] : Colors.orange[700],
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          balance >= 0 ? 'Balance Positivo' : 'Déficit',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Bs. ${NumberFormat('#,##0.00').format(balance.abs())}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: balance >= 0
                                ? Colors.blue[700]
                                : Colors.orange[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Información adicional
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Periodo: ${_monthlyTotals.length} meses',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  'Última actualización: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
