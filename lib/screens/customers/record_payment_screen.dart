import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/customer.dart';
import '../../models/payment.dart';
import '../../providers/customer_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_buttons.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_states.dart';
import '../../widgets/common/db_text_field.dart';

class RecordPaymentScreen extends StatefulWidget {
  final String customerId;
  const RecordPaymentScreen({super.key, required this.customerId});

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  Customer? _customer;
  int _balance = 0;
  bool _loading = true;
  bool _saving = false;

  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  int _enteredAmount = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _amountCtrl.addListener(() {
      final v = int.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0;
      setState(() => _enteredAmount = v);
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _customer = await context.read<CustomerProvider>().getById(
      widget.customerId,
    );
    _balance = await context.read<TransactionProvider>().getCustomerBalance(
      widget.customerId,
    );
    if (mounted) setState(() => _loading = false);
  }

  void _setAmount(int amount) {
    _amountCtrl.text = amount.toString();
    setState(() => _enteredAmount = amount);
  }

  Future<void> _save() async {
    if (_enteredAmount <= 0) {
      _showError('Amount must be greater than zero');
      return;
    }
    if (_enteredAmount > _balance) {
      _showError(
        context.trCurrent(
          'Amount cannot exceed the outstanding balance of {amount}',
          arguments: {'amount': Formatters.amount(_balance)},
        ),
      );
      return;
    }

    final confirm = await DbConfirmDialog.show(
      context,
      title: 'Record Payment',
      message: context.trCurrent(
        'Record payment of {amount} from {name}?',
        arguments: {
          'amount': Formatters.amount(_enteredAmount),
          'name': _customer!.name,
        },
      ),
      confirmLabel: 'Record Payment',
    );
    if (!confirm) return;

    setState(() => _saving = true);
    try {
      await context.read<TransactionProvider>().recordPayment(
        customerId: widget.customerId,
        amount: _enteredAmount,
        method: _method,
        externalReference: _refCtrl.text.trim().isEmpty
            ? null
            : _refCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(context.trCurrent('Payment recorded successfully')),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      _showError(
        context.trCurrent('Failed to save: {error}', arguments: {'error': e}),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.trCurrent(msg)),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  int get _newBalance => _balance - _enteredAmount;

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: DbLoadingState());
    if (_customer == null)
      return Scaffold(
        appBar: AppBar(),
        body: const DbErrorState(message: 'Customer not found'),
      );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.tr('Record Payment'),
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Customer + Balance Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                CustomerAvatar(initials: _customer!.initials),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _customer!.name,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        _customer!.phone,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      context.tr('Outstanding'),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    DbAmountText(
                      amount: _balance,
                      color: AppColors.danger,
                      fontSize: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Amount
          Text(
            context.tr('Amount Received'),
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              suffixText: 'RWF',
              suffixStyle: GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick amounts
          Row(
            children: [
              _QuickAmountBtn(
                label: 'Full Balance',
                onTap: () => _setAmount(_balance),
              ),
              const SizedBox(width: 8),
              _QuickAmountBtn(
                label: 'Half',
                onTap: () => _setAmount((_balance / 2).round()),
              ),
              const SizedBox(width: 8),
              _QuickAmountBtn(label: 'Clear', onTap: () => _setAmount(0)),
            ],
          ),
          const SizedBox(height: 20),

          // Payment Method
          Text(
            context.tr('Payment Method'),
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: PaymentMethod.values.map((m) {
              final selected = _method == m;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: m != PaymentMethod.bankTransfer ? 8 : 0,
                  ),
                  child: GestureDetector(
                    onTap: () => setState(() => _method = m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.divider,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _methodIcon(m),
                            size: 20,
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr(m.label),
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          DbTextField(
            label: 'Reference (optional)',
            hint: 'e.g. MoMo transaction ID',
            controller: _refCtrl,
          ),
          const SizedBox(height: 12),
          DbTextField(
            label: 'Notes (optional)',
            hint: 'Any notes...',
            controller: _notesCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: 20),

          // Live balance preview
          if (_enteredAmount > 0)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _newBalance <= 0
                    ? AppColors.successLight
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _newBalance <= 0
                      ? AppColors.success
                      : AppColors.primary,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('New Remaining Balance:'),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  DbAmountText(
                    amount: _newBalance < 0 ? 0 : _newBalance,
                    color: _newBalance <= 0
                        ? AppColors.success
                        : AppColors.primary,
                    fontSize: 15,
                  ),
                ],
              ),
            ),

          const SizedBox(height: 24),
          DbPrimaryButton(
            label: 'Record Payment',
            loading: _saving,
            onPressed: _save,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  IconData _methodIcon(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.cash:
        return Icons.payments_outlined;
      case PaymentMethod.mobileMoney:
        return Icons.phone_android_outlined;
      case PaymentMethod.bankTransfer:
        return Icons.account_balance_outlined;
    }
  }
}

class _QuickAmountBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickAmountBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.divider),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 10),
          minimumSize: Size.zero,
        ),
        child: Text(
          context.tr(label),
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
