import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/customer.dart';
import '../../models/debt_transaction.dart';
import '../../models/payment.dart';
import '../../providers/customer_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_states.dart';
import '../../providers/settings_provider.dart';
import '../../services/report_service.dart';

class CustomerAccountScreen extends StatefulWidget {
  final String customerId;
  const CustomerAccountScreen({super.key, required this.customerId});

  @override
  State<CustomerAccountScreen> createState() => _CustomerAccountScreenState();
}

class _CustomerAccountScreenState extends State<CustomerAccountScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  Customer? _customer;
  int _totalDebt = 0;
  int _totalPaid = 0;
  bool _loading = true;
  List<DebtTransaction> _debts = [];
  List<Payment> _payments = [];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final txn = context.read<TransactionProvider>();
    _customer = await context.read<CustomerProvider>().getById(
      widget.customerId,
    );
    _totalDebt = await txn.getCustomerDebt(widget.customerId);
    _totalPaid = await txn.getCustomerPaid(widget.customerId);
    _debts = await txn.getDebtsForCustomer(widget.customerId);
    _payments = await txn.getPaymentsForCustomer(widget.customerId);
    if (mounted) setState(() => _loading = false);
  }

  int get _balance => _totalDebt - _totalPaid;

  Future<void> _previewStatement() async {
    if (_customer == null) return;
    final now = DateTime.now();
    final from = DateTime(now.year, now.month - 1, now.day);
    await ReportService(language: context.read<SettingsProvider>().language)
        .previewCustomerStatement(
          businessName: context.read<SettingsProvider>().businessName,
          customer: _customer!,
          from: from,
          to: now,
          debts: _debts,
          payments: _payments,
          openingBalance: _balance - (_totalDebt - _totalPaid),
        );
  }

  Future<void> _saveStatement() async {
    if (_customer == null) return;
    try {
      final now = DateTime.now();
      final from = DateTime(now.year, now.month - 1, now.day);
      final bytes =
          await ReportService(
            language: context.read<SettingsProvider>().language,
          ).buildCustomerStatement(
            businessName: context.read<SettingsProvider>().businessName,
            customer: _customer!,
            from: from,
            to: now,
            debts: _debts,
            payments: _payments,
            openingBalance: _balance - (_totalDebt - _totalPaid),
          );
      final path = await ReportService().savePdf(
        fileName:
            'DBM_statement_${_customer!.name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_')}.pdf',
        bytes: bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.trCurrent(
              path == null
                  ? 'PDF save was cancelled'
                  : 'Statement PDF saved successfully',
            ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${context.trCurrent('Could not save statement')}: $error',
          ),
        ),
      );
    }
  }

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
          _customer!.name,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: context.tr('Statement PDF'),
            onSelected: (value) {
              if (value == 'preview') _previewStatement();
              if (value == 'save') _saveStatement();
            },
            itemBuilder: (menuContext) => [
              PopupMenuItem(
                value: 'preview',
                child: Text(menuContext.tr('Preview and Print')),
              ),
              PopupMenuItem(
                value: 'save',
                child: Text(menuContext.tr('Save PDF')),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context
                .push('/customers/edit/${_customer!.id}')
                .then((_) => _load()),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'archive') {
                final confirm = await DbConfirmDialog.show(
                  context,
                  title: context.tr('Archive Customer'),
                  message:
                      'Archive ${_customer!.name}? They will be hidden from the main list.',
                  confirmLabel: 'Archive',
                  isDanger: true,
                );
                if (confirm && mounted) {
                  await context.read<CustomerProvider>().archiveCustomer(
                    _customer!.id,
                  );
                  if (mounted) context.pop();
                }
              }
            },
            itemBuilder: (menuContext) => [
              PopupMenuItem(
                value: 'archive',
                child: Text(menuContext.tr('Archive Customer')),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          labelStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          tabs: [
            Tab(text: context.tr('Debt History')),
            Tab(text: context.tr('Payments')),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildSummary(),
          _buildActions(context),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _DebtHistoryTab(debts: _debts, onRefresh: _load),
                _PaymentHistoryTab(payments: _payments, onRefresh: _load),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CustomerAvatar(initials: _customer!.initials, size: 52),
          const SizedBox(width: 14),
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
                if (_customer!.address != null)
                  Text(
                    _customer!.address!,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          _SummaryCol(
            label: 'Total Debt',
            amount: _totalDebt,
            color: AppColors.danger,
          ),
          _divider(),
          _SummaryCol(
            label: 'Total Paid',
            amount: _totalPaid,
            color: AppColors.success,
          ),
          _divider(),
          _SummaryCol(
            label: 'Balance',
            amount: _balance,
            color: AppColors.primary,
            large: true,
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 40,
    color: AppColors.divider,
    margin: const EdgeInsets.symmetric(horizontal: 8),
  );

  Widget _buildActions(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => context
                  .push('${AppRoutes.addDebt}?customerId=${_customer!.id}')
                  .then((_) => _load()),
              icon: const Icon(Icons.add_card_outlined, size: 18),
              label: Text(context.tr('Add Debt')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(0, 48),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => context
                  .push(
                    '${AppRoutes.recordPayment}?customerId=${_customer!.id}',
                  )
                  .then((_) => _load()),
              icon: const Icon(Icons.payments_outlined, size: 18),
              label: Text(context.tr('Payment')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(0, 48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCol extends StatelessWidget {
  final String label;
  final int amount;
  final Color color;
  final bool large;

  const _SummaryCol({
    required this.label,
    required this.amount,
    required this.color,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            context.tr(label),
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              Formatters.amountCompact(amount),
              style: GoogleFonts.inter(
                fontSize: large ? 18 : 15,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Text(
            'RWF',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DebtHistoryTab extends StatelessWidget {
  final List<DebtTransaction> debts;
  final VoidCallback onRefresh;

  const _DebtHistoryTab({required this.debts, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (debts.isEmpty) {
      return const DbEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No debts recorded',
        subtitle: 'Debt transactions will appear here.',
      );
    }
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: debts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _DebtCard(debt: debts[i]),
      ),
    );
  }
}

class _DebtCard extends StatefulWidget {
  final DebtTransaction debt;
  const _DebtCard({required this.debt});

  @override
  State<_DebtCard> createState() => _DebtCardState();
}

class _DebtCardState extends State<_DebtCard> {
  List<DebtItem> _items = [];
  bool _expanded = false;
  bool _loaded = false;

  Future<void> _loadItems() async {
    if (_loaded) return;
    final items = await context.read<TransactionProvider>().getItemsForDebt(
      widget.debt.id,
    );
    if (mounted)
      setState(() {
        _items = items;
        _loaded = true;
      });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() => _expanded = !_expanded);
              if (!_loaded) _loadItems();
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.receipt_outlined,
                      size: 18,
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.debt.reference,
                          style: GoogleFonts.robotoMono(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          Formatters.dateTime(widget.debt.createdAt),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Tariff v${widget.debt.tariffVersionNumber}',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      DbAmountText(
                        amount: widget.debt.totalAmount,
                        color: AppColors.danger,
                        fontSize: 14,
                      ),
                      Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            if (!_loaded)
              const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    ..._items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.productName} x ${item.quantity} ${item.productUnit}',
                                style: GoogleFonts.inter(fontSize: 13),
                              ),
                            ),
                            DbAmountText(amount: item.subtotal, fontSize: 13),
                          ],
                        ),
                      ),
                    ),
                    if (widget.debt.notes != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Note: ${widget.debt.notes}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _PaymentHistoryTab extends StatelessWidget {
  final List<Payment> payments;
  final VoidCallback onRefresh;

  const _PaymentHistoryTab({required this.payments, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return const DbEmptyState(
        icon: Icons.payments_outlined,
        title: 'No payments yet',
        subtitle: 'Payment records will appear here.',
      );
    }
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: payments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _PaymentCard(payment: payments[i]),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final Payment payment;
  const _PaymentCard({required this.payment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.payments_outlined,
              size: 18,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.reference,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  Formatters.dateTime(payment.createdAt),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  payment.method.label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (payment.notes != null)
                  Text(
                    payment.notes!,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          DbAmountText(
            amount: payment.amount,
            color: AppColors.success,
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}
