import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../utils/formatters.dart';
import '../../utils/localizations.dart';

import '../../constants/app_colors.dart';
import '../../models/customer.dart';
import '../../models/debt_transaction.dart';
import '../../models/payment.dart';
import '../../providers/customer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/report_service.dart';
import '../../routes/app_router.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _dailyDate = DateTime.now();
  DateTime _from = DateTime.now().subtract(const Duration(days: 30));
  DateTime _to = DateTime.now();
  String? _selectedCustomerId;
  ReportService get _reportService =>
      ReportService(language: context.read<SettingsProvider>().language);

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<CustomerProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('Reports')),
        actions: [
          IconButton(
            tooltip: context.tr('Save daily report PDF'),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _saveDailyReport,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportCard(
            icon: Icons.today_outlined,
            title: 'Daily Business Report',
            subtitle: 'Today\'s closing summary',
            onTap: _dailyReport,
            trailing: OutlinedButton(
              onPressed: _pickDailyDate,
              child: Text(context.tr('Select date')),
            ),
          ),
          const SizedBox(height: 12),
          _ReportCard(
            icon: Icons.person_outline,
            title: 'Customer Statement',
            subtitle: 'Pick a customer and date range',
            onTap: customers.activeCustomers.isEmpty
                ? null
                : _customerStatement,
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButton<String>(
                  value: _selectedCustomerId,
                  isExpanded: true,
                  hint: Text(context.tr('Customer')),
                  items: customers.activeCustomers
                      .map(
                        (customer) => DropdownMenuItem(
                          value: customer.id,
                          child: Text(customer.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedCustomerId = value),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _pickFromDate,
                        child: Text(
                          '${context.tr('From')}: ${Formatters.date(_from)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _pickToDate,
                        child: Text(
                          '${context.tr('To')}: ${Formatters.date(_to)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _selectedCustomerId == null
                        ? null
                        : _saveCustomerStatement,
                    icon: const Icon(Icons.save_alt_outlined),
                    label: Text(context.tr('Save customer statement PDF')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _ReportCard(
            icon: Icons.liquor_outlined,
            title: 'Bottle Reports',
            subtitle: 'Bottle activity by customer and classification',
            onTap: () => context.push(AppRoutes.bottleReports),
            trailing: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.tr(
                  'View bottle summaries, filter dates, and export PDF.',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDailyDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dailyDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _dailyDate = date);
  }

  Future<void> _pickFromDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _from,
      firstDate: DateTime(2020),
      lastDate: _to,
    );
    if (date != null) setState(() => _from = date);
  }

  Future<void> _pickToDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _to,
      firstDate: _from,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _to = date);
  }

  Future<void> _dailyReport() async {
    final start = DateTime(_dailyDate.year, _dailyDate.month, _dailyDate.day);
    final end = start.add(const Duration(days: 1));
    final txn = context.read<TransactionProvider>();
    final debts = await txn.getDebtsByDateRange(start, end);
    final payments = await txn.getPaymentsByDateRange(start, end);
    if (!mounted) return;
    await _reportService.previewDaily(
      businessName: context.read<SettingsProvider>().businessName,
      date: _dailyDate,
      debts: debts,
      payments: payments,
    );
  }

  Future<void> _saveDailyReport() async {
    try {
      final start = DateTime(_dailyDate.year, _dailyDate.month, _dailyDate.day);
      final end = start.add(const Duration(days: 1));
      final txn = context.read<TransactionProvider>();
      final debts = await txn.getDebtsByDateRange(start, end);
      final payments = await txn.getPaymentsByDateRange(start, end);
      if (!mounted) return;
      final bytes = await _reportService.buildDaily(
        businessName: context.read<SettingsProvider>().businessName,
        date: _dailyDate,
        debts: debts,
        payments: payments,
      );
      final path = await _reportService.savePdf(
        fileName: 'DBM_daily_report_${Formatters.dateForFile(_dailyDate)}.pdf',
        bytes: bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path == null
                ? context.trCurrent('PDF save was cancelled')
                : context.trCurrent('PDF saved successfully'),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.trCurrent(
              'Could not save PDF: {error}',
              arguments: {'error': error},
            ),
          ),
        ),
      );
    }
  }

  Future<void> _customerStatement() async {
    final data = await _loadCustomerStatementData();
    if (data == null || !mounted) return;
    await _reportService.previewCustomerStatement(
      businessName: context.read<SettingsProvider>().businessName,
      customer: data.customer,
      from: data.from,
      to: data.to,
      debts: data.debts,
      payments: data.payments,
      openingBalance: data.openingBalance,
    );
  }

  Future<void> _saveCustomerStatement() async {
    try {
      final data = await _loadCustomerStatementData();
      if (data == null || !mounted) return;
      final bytes = await _reportService.buildCustomerStatement(
        businessName: context.read<SettingsProvider>().businessName,
        customer: data.customer,
        from: data.from,
        to: data.to,
        debts: data.debts,
        payments: data.payments,
        openingBalance: data.openingBalance,
      );
      final path = await _reportService.savePdf(
        fileName:
            'DBM_statement_${Formatters.dateForFile(data.from)}_${Formatters.dateForFile(data.to)}.pdf',
        bytes: bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path == null
                ? context.trCurrent('PDF save was cancelled')
                : context.trCurrent(
                    'Customer statement PDF saved successfully',
                  ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.trCurrent(
              'Could not save customer statement: {error}',
              arguments: {'error': error},
            ),
          ),
        ),
      );
    }
  }

  Future<_CustomerStatementData?> _loadCustomerStatementData() async {
    final customerId = _selectedCustomerId;
    if (customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.trCurrent('Select a customer first'))),
      );
      return null;
    }
    final customer = await context.read<CustomerProvider>().getById(customerId);
    if (!mounted) return null;
    if (customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.trCurrent('Customer was not found'))),
      );
      return null;
    }

    final txn = context.read<TransactionProvider>();
    final from = _from;
    final to = _to;
    final rangeStart = DateTime(from.year, from.month, from.day);
    final rangeEnd = DateTime(
      to.year,
      to.month,
      to.day,
    ).add(const Duration(days: 1));
    final debts = await txn.getDebtsByCustomerAndRange(
      customer.id,
      rangeStart,
      rangeEnd,
    );
    final payments = await txn.getPaymentsByCustomerAndRange(
      customer.id,
      rangeStart,
      rangeEnd,
    );
    final debtTotal = debts.fold<int>(0, (sum, debt) => sum + debt.totalAmount);
    final paidTotal = payments.fold<int>(
      0,
      (sum, payment) => sum + payment.amount,
    );
    final currentBalance = await txn.getCustomerBalance(customer.id);
    if (!mounted) return null;

    return _CustomerStatementData(
      customer: customer,
      from: from,
      to: to,
      debts: debts,
      payments: payments,
      openingBalance: currentBalance - (debtTotal - paidTotal),
    );
  }
}

class _CustomerStatementData {
  final Customer customer;
  final DateTime from;
  final DateTime to;
  final List<DebtTransaction> debts;
  final List<Payment> payments;
  final int openingBalance;

  const _CustomerStatementData({
    required this.customer,
    required this.from,
    required this.to,
    required this.debts,
    required this.payments,
    required this.openingBalance,
  });
}

class _ReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget trailing;

  const _ReportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(title),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          context.tr(subtitle),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
