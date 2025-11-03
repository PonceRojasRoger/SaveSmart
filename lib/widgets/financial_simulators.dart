import 'package:flutter/material.dart';
import '../models/bolivian_bank_model.dart';
import '../services/bolivian_bank_service.dart';
import '../constants/app_colors.dart';
import '../constants/text_styles.dart';

class LoanSimulatorWidget extends StatefulWidget {
  const LoanSimulatorWidget({super.key});

  @override
  State<LoanSimulatorWidget> createState() => _LoanSimulatorWidgetState();
}

class _LoanSimulatorWidgetState extends State<LoanSimulatorWidget> {
  final _amountController = TextEditingController();
  final _termController = TextEditingController(text: '12');
  final BolivianBankService _bankService = BolivianBankService();

  LoanType _selectedLoanType = LoanType.personal;
  List<BankLoanOffer> _offers = [];
  bool _isCalculating = false;

  @override
  void dispose() {
    _amountController.dispose();
    _termController.dispose();
    super.dispose();
  }

  void _calculateOffers() async {
    if (_amountController.text.isEmpty || _termController.text.isEmpty) {
      return;
    }

    setState(() => _isCalculating = true);

    try {
      final amount = double.parse(_amountController.text);
      final term = int.parse(_termController.text);

      final offers = _bankService.getBestLoanRates(
        loanType: _selectedLoanType,
        amount: amount,
        termMonths: term,
      );

      setState(() {
        _offers = offers;
        _isCalculating = false;
      });
    } catch (e) {
      setState(() => _isCalculating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error en los valores ingresados')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Simular Préstamo', style: TextStyles.headingStyle),
            const SizedBox(height: 16),

            // Tipo de préstamo
            DropdownButtonFormField<LoanType>(
              value: _selectedLoanType,
              decoration: const InputDecoration(
                labelText: 'Tipo de Préstamo',
                border: OutlineInputBorder(),
              ),
              items: LoanType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getLoanTypeName(type)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedLoanType = value!;
                  _offers.clear();
                });
              },
            ),

            const SizedBox(height: 16),

            // Monto
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monto (Bs.)',
                border: OutlineInputBorder(),
                prefixText: 'Bs. ',
              ),
              onChanged: (value) => _offers.clear(),
            ),

            const SizedBox(height: 16),

            // Plazo
            TextFormField(
              controller: _termController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Plazo (meses)',
                border: OutlineInputBorder(),
                suffixText: 'meses',
              ),
              onChanged: (value) => _offers.clear(),
            ),

            const SizedBox(height: 16),

            // Botón calcular
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCalculating ? null : _calculateOffers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: _isCalculating
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simular'),
              ),
            ),

            // Resultados
            if (_offers.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Ofertas Disponibles:', style: TextStyles.headingStyle),
              const SizedBox(height: 16),
              ..._offers.take(3).map((offer) => _buildOfferCard(offer)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(BankLoanOffer offer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  offer.bank.shortName,
                  style: TextStyles.headingStyle.copyWith(fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${offer.interestRate.toStringAsFixed(2)}%',
                    style: TextStyles.bodyStyle.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cuota Mensual:', style: TextStyles.captionStyle),
                    Text(
                      'Bs. ${offer.monthlyPayment.toStringAsFixed(2)}',
                      style: TextStyles.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Interés Total:', style: TextStyles.captionStyle),
                    Text(
                      'Bs. ${offer.totalInterest.toStringAsFixed(2)}',
                      style: TextStyles.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getLoanTypeName(LoanType type) {
    switch (type) {
      case LoanType.personal:
        return 'Personal';
      case LoanType.housing:
        return 'Vivienda';
      case LoanType.automotive:
        return 'Automotriz';
      case LoanType.business:
        return 'Empresarial';
      case LoanType.microCredit:
        return 'Microcrédito';
    }
  }
}

class DepositSimulatorWidget extends StatefulWidget {
  const DepositSimulatorWidget({super.key});

  @override
  State<DepositSimulatorWidget> createState() => _DepositSimulatorWidgetState();
}

class _DepositSimulatorWidgetState extends State<DepositSimulatorWidget> {
  final _amountController = TextEditingController();
  final _termController = TextEditingController(text: '12');
  final BolivianBankService _bankService = BolivianBankService();

  DepositType _selectedDepositType = DepositType.fixedTerm;
  List<BankDepositOffer> _offers = [];
  bool _isCalculating = false;

  @override
  void dispose() {
    _amountController.dispose();
    _termController.dispose();
    super.dispose();
  }

  void _calculateOffers() async {
    if (_amountController.text.isEmpty || _termController.text.isEmpty) {
      return;
    }

    setState(() => _isCalculating = true);

    try {
      final amount = double.parse(_amountController.text);
      final term = int.parse(_termController.text);

      final offers = _bankService.getBestDepositRates(
        depositType: _selectedDepositType,
        amount: amount,
        termMonths: term,
      );

      setState(() {
        _offers = offers;
        _isCalculating = false;
      });
    } catch (e) {
      setState(() => _isCalculating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error en los valores ingresados')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Simular Depósito', style: TextStyles.headingStyle),
            const SizedBox(height: 16),

            // Tipo de depósito
            DropdownButtonFormField<DepositType>(
              value: _selectedDepositType,
              decoration: const InputDecoration(
                labelText: 'Tipo de Depósito',
                border: OutlineInputBorder(),
              ),
              items: DepositType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getDepositTypeName(type)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDepositType = value!;
                  _offers.clear();
                });
              },
            ),

            const SizedBox(height: 16),

            // Monto
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monto (Bs.)',
                border: OutlineInputBorder(),
                prefixText: 'Bs. ',
              ),
              onChanged: (value) => _offers.clear(),
            ),

            const SizedBox(height: 16),

            // Plazo
            TextFormField(
              controller: _termController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Plazo (meses)',
                border: OutlineInputBorder(),
                suffixText: 'meses',
              ),
              onChanged: (value) => _offers.clear(),
            ),

            const SizedBox(height: 16),

            // Botón calcular
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCalculating ? null : _calculateOffers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: _isCalculating
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simular'),
              ),
            ),

            // Resultados
            if (_offers.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Ofertas Disponibles:', style: TextStyles.headingStyle),
              const SizedBox(height: 16),
              ..._offers.take(3).map((offer) => _buildOfferCard(offer)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(BankDepositOffer offer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  offer.bank.shortName,
                  style: TextStyles.headingStyle.copyWith(fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${offer.interestRate.toStringAsFixed(2)}%',
                    style: TextStyles.bodyStyle.copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Monto Final:', style: TextStyles.captionStyle),
                    Text(
                      'Bs. ${offer.finalAmount.toStringAsFixed(2)}',
                      style: TextStyles.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Interés Ganado:', style: TextStyles.captionStyle),
                    Text(
                      'Bs. ${offer.totalInterest.toStringAsFixed(2)}',
                      style: TextStyles.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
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
