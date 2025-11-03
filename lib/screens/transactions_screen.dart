import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_button.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();

  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  String? _error;

  // Filtros
  TransactionType? _filterType;
  TransactionCategory? _filterCategory;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final user = _authService.currentUser;
      if (user != null) {
        _transactionService.getUserTransactions(user.uid).listen((
          transactions,
        ) {
          setState(() {
            _transactions = _applyFilters(transactions);
            _isLoading = false;
          });
        });
      } else {
        setState(() {
          _error = 'Usuario no autenticado';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar transacciones: $e';
        _isLoading = false;
      });
    }
  }

  List<TransactionModel> _applyFilters(List<TransactionModel> transactions) {
    var filtered = transactions;

    if (_filterType != null) {
      filtered = filtered.where((t) => t.type == _filterType).toList();
    }

    if (_filterCategory != null) {
      filtered = filtered.where((t) => t.category == _filterCategory).toList();
    }

    if (_filterStartDate != null) {
      filtered = filtered
          .where((t) => t.date.isAfter(_filterStartDate!))
          .toList();
    }

    if (_filterEndDate != null) {
      filtered = filtered
          .where((t) => t.date.isBefore(_filterEndDate!))
          .toList();
    }

    return filtered;
  }

  Future<void> _deleteTransaction(String transactionId) async {
    try {
      await _transactionService.deleteTransaction(transactionId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transacción eliminada exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al eliminar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => _FilterDialog(
        filterType: _filterType,
        filterCategory: _filterCategory,
        filterStartDate: _filterStartDate,
        filterEndDate: _filterEndDate,
        onApply: (type, category, startDate, endDate) {
          setState(() {
            _filterType = type;
            _filterCategory = category;
            _filterStartDate = startDate;
            _filterEndDate = endDate;
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _filterType = null;
      _filterCategory = null;
      _filterStartDate = null;
      _filterEndDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Transacciones',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros activos
          if (_filterType != null ||
              _filterCategory != null ||
              _filterStartDate != null ||
              _filterEndDate != null)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _getFilterDescription(),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text(
                      'Limpiar',
                      style: TextStyle(color: Color(0xFF4ECDC4)),
                    ),
                  ),
                ],
              ),
            ),

          // Lista de transacciones
          Expanded(child: _buildTransactionsList()),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF4ECDC4)),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            CustomButton(text: 'Reintentar', onPressed: _loadTransactions),
          ],
        ),
      );
    }

    if (_transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No hay transacciones',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Agrega tu primera transacción desde el dashboard',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _transactions.length,
      itemBuilder: (context, index) {
        final transaction = _transactions[index];
        return _buildTransactionItem(transaction);
      },
    );
  }

  Widget _buildTransactionItem(TransactionModel transaction) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: transaction.type == TransactionType.income
                ? Colors.green.withOpacity(0.2)
                : Colors.red.withOpacity(0.2),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(
            transaction.type == TransactionType.income
                ? Icons.arrow_upward
                : Icons.arrow_downward,
            color: transaction.type == TransactionType.income
                ? Colors.green
                : Colors.red,
          ),
        ),
        title: Text(
          transaction.description,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              _getCategoryName(transaction.category),
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('dd/MM/yyyy').format(transaction.date),
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${transaction.type == TransactionType.income ? '+' : '-'}Bs. ${transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(
                color: transaction.type == TransactionType.income
                    ? Colors.green
                    : Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (value) {
                if (value == 'delete') {
                  _showDeleteConfirmation(transaction);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Eliminar'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(TransactionModel transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[800],
        title: const Text(
          'Eliminar Transacción',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${transaction.description}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteTransaction(transaction.id);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _getFilterDescription() {
    List<String> filters = [];

    if (_filterType != null) {
      filters.add(
        'Tipo: ${_filterType == TransactionType.income ? 'Ingreso' : 'Gasto'}',
      );
    }

    if (_filterCategory != null) {
      filters.add('Categoría: ${_getCategoryName(_filterCategory!)}');
    }

    if (_filterStartDate != null) {
      filters.add(
        'Desde: ${DateFormat('dd/MM/yyyy').format(_filterStartDate!)}',
      );
    }

    if (_filterEndDate != null) {
      filters.add('Hasta: ${DateFormat('dd/MM/yyyy').format(_filterEndDate!)}');
    }

    return filters.join(' • ');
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
        return 'Luz/Agua';
      case TransactionCategory.other:
        return 'Otros';
    }
  }
}

class _FilterDialog extends StatefulWidget {
  final TransactionType? filterType;
  final TransactionCategory? filterCategory;
  final DateTime? filterStartDate;
  final DateTime? filterEndDate;
  final Function(TransactionType?, TransactionCategory?, DateTime?, DateTime?)
  onApply;

  const _FilterDialog({
    required this.filterType,
    required this.filterCategory,
    required this.filterStartDate,
    required this.filterEndDate,
    required this.onApply,
  });

  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  TransactionType? _selectedType;
  TransactionCategory? _selectedCategory;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.filterType;
    _selectedCategory = widget.filterCategory;
    _startDate = widget.filterStartDate;
    _endDate = widget.filterEndDate;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey[800],
      title: const Text('Filtros', style: TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tipo de transacción
          DropdownButtonFormField<TransactionType?>(
            value: _selectedType,
            decoration: const InputDecoration(
              labelText: 'Tipo',
              labelStyle: TextStyle(color: Colors.white70),
            ),
            dropdownColor: Colors.grey[800],
            style: const TextStyle(color: Colors.white),
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              const DropdownMenuItem(
                value: TransactionType.income,
                child: Text('Ingresos'),
              ),
              const DropdownMenuItem(
                value: TransactionType.expense,
                child: Text('Gastos'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedType = value;
                if (value == null) {
                  _selectedCategory = null;
                }
              });
            },
          ),

          const SizedBox(height: 16),

          // Categoría
          if (_selectedType != null)
            DropdownButtonFormField<TransactionCategory?>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                labelStyle: TextStyle(color: Colors.white70),
              ),
              dropdownColor: Colors.grey[800],
              style: const TextStyle(color: Colors.white),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                ..._getCategoriesForType(_selectedType!).map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(_getCategoryName(category)),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onApply(
              _selectedType,
              _selectedCategory,
              _startDate,
              _endDate,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4ECDC4),
          ),
          child: const Text('Aplicar'),
        ),
      ],
    );
  }

  List<TransactionCategory> _getCategoriesForType(TransactionType type) {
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

  String _getCategoryName(TransactionCategory category) {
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
