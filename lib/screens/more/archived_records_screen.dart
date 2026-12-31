import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../providers/customer_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_states.dart';

class ArchivedRecordsScreen extends StatefulWidget {
  const ArchivedRecordsScreen({super.key});

  @override
  State<ArchivedRecordsScreen> createState() => _ArchivedRecordsScreenState();
}

class _ArchivedRecordsScreenState extends State<ArchivedRecordsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _loading = true;
  List<dynamic> _customers = [];
  List<dynamic> _debts = [];
  List<dynamic> _payments = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    final customers = await context.read<CustomerProvider>().getArchived();
    final transaction = context.read<TransactionProvider>();
    final debts = await transaction.getArchivedDebts();
    final payments = await transaction.getArchivedPayments();
    if (!mounted) return;
    setState(() {
      _customers = customers;
      _debts = debts;
      _payments = payments;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('Archived Records')),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: context.tr('Customers')),
            Tab(text: context.tr('Debts')),
            Tab(text: context.tr('Payments')),
          ],
        ),
      ),
      body: _loading
          ? DbLoadingState(message: context.tr('Loading archived records...'))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCustomerList(),
                _buildDebtList(),
                _buildPaymentList(),
              ],
            ),
    );
  }

  Widget _buildCustomerList() {
    if (_customers.isEmpty) {
      return const DbEmptyState(
        icon: Icons.archive_outlined,
        title: 'No archived customers',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _customers.length,
        itemBuilder: (_, index) {
          final customer = _customers[index];
          return Card(
            child: ListTile(
              title: Text(customer.name),
              subtitle: Text(customer.phone),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: context.tr('Restore'),
                    icon: const Icon(Icons.restore, color: AppColors.success),
                    onPressed: () => _restoreCustomer(customer.id),
                  ),
                  IconButton(
                    tooltip: context.tr('Delete permanently'),
                    icon: const Icon(
                      Icons.delete_forever,
                      color: AppColors.danger,
                    ),
                    onPressed: () =>
                        _deleteCustomer(customer.id, customer.name),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDebtList() {
    if (_debts.isEmpty) {
      return const DbEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No archived debts',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _debts.length,
        itemBuilder: (_, index) {
          final debt = _debts[index];
          return Card(
            child: ListTile(
              title: Text(debt.reference),
              subtitle: Text(Formatters.dateTime(debt.createdAt)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(Formatters.amount(debt.totalAmount)),
                  IconButton(
                    tooltip: context.tr('Restore'),
                    icon: const Icon(Icons.restore, color: AppColors.success),
                    onPressed: () => _restoreDebt(debt.id),
                  ),
                  IconButton(
                    tooltip: context.tr('Delete permanently'),
                    icon: const Icon(
                      Icons.delete_forever,
                      color: AppColors.danger,
                    ),
                    onPressed: () => _deleteDebt(debt.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentList() {
    if (_payments.isEmpty) {
      return const DbEmptyState(
        icon: Icons.payments_outlined,
        title: 'No archived payments',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _payments.length,
        itemBuilder: (_, index) {
          final payment = _payments[index];
          return Card(
            child: ListTile(
              title: Text(payment.reference),
              subtitle: Text(Formatters.dateTime(payment.createdAt)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(Formatters.amount(payment.amount)),
                  IconButton(
                    tooltip: context.tr('Restore'),
                    icon: const Icon(Icons.restore, color: AppColors.success),
                    onPressed: () => _restorePayment(payment.id),
                  ),
                  IconButton(
                    tooltip: context.tr('Delete permanently'),
                    icon: const Icon(
                      Icons.delete_forever,
                      color: AppColors.danger,
                    ),
                    onPressed: () => _deletePayment(payment.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _restoreCustomer(String id) async {
    await context.read<CustomerProvider>().restoreCustomer(id);
    await _load();
  }

  Future<void> _restoreDebt(String id) async {
    await context.read<TransactionProvider>().restoreDebt(id);
    await _load();
  }

  Future<void> _restorePayment(String id) async {
    await context.read<TransactionProvider>().restorePayment(id);
    await _load();
  }

  Future<void> _deleteCustomer(String id, String name) async {
    final confirmed = await DbConfirmDialog.show(
      context,
      title: 'Delete customer permanently?',
      message:
          'This permanently deletes $name and all of their debt and payment records.',
      confirmLabel: 'Delete Permanently',
      isDanger: true,
    );
    if (!confirmed) return;
    await context.read<CustomerProvider>().permanentlyDeleteCustomer(id);
    await _load();
  }

  Future<void> _deleteDebt(String id) async {
    final confirmed = await DbConfirmDialog.show(
      context,
      title: 'Delete debt permanently?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete Permanently',
      isDanger: true,
    );
    if (!confirmed) return;
    await context.read<TransactionProvider>().permanentlyDeleteDebt(id);
    await _load();
  }

  Future<void> _deletePayment(String id) async {
    final confirmed = await DbConfirmDialog.show(
      context,
      title: 'Delete payment permanently?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete Permanently',
      isDanger: true,
    );
    if (!confirmed) return;
    await context.read<TransactionProvider>().permanentlyDeletePayment(id);
    await _load();
  }
}
