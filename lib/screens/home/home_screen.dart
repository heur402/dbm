import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../providers/customer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_stat_card.dart';
import '../../widgets/common/db_states.dart';
import '../../widgets/common/db_section_header_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    await Future.wait([
      context.read<CustomerProvider>().loadAll(),
      context.read<TransactionProvider>().loadSummary(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final customers = context.watch<CustomerProvider>();
    final txn = context.watch<TransactionProvider>();
    final hasData = customers.activeCustomers.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/branding/dbm_logo.png',
              width: 48,
              height: 48,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                settings.businessName,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.go(AppRoutes.customers),
          ),
          IconButton(
            icon: const Icon(Icons.liquor_outlined),
            tooltip: context.tr('Bottle Tracker'),
            onPressed: () => context.go(AppRoutes.bottles),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: customers.loading || txn.loading
            ? DbLoadingState(message: context.tr('Loading your dashboard...'))
            : hasData
            ? _buildDashboard(context, settings, customers, txn)
            : _buildWelcome(context),
      ),
    );
  }

  Widget _buildWelcome(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 200,
        child: DbEmptyState(
          icon: Icons.store_outlined,
          title: context.tr('Welcome to DBM'),
          subtitle: context.tr(
            'Your professional debt management system.\nStart by adding your first customer.',
          ),
          actionLabel: context.tr('Add Your First Customer'),
          onAction: () => context.push(AppRoutes.addCustomer),
        ),
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    SettingsProvider settings,
    CustomerProvider customers,
    TransactionProvider txn,
  ) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, dd MMMM yyyy').format(now);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting
          Text(
            '${context.tr(Formatters.greeting())},',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            settings.businessName,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            dateStr,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),

          // Financial Summary Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 4 : 2;
              final usableWidth = constraints.maxWidth - (12 * (columns - 1));
              final cardWidth = usableWidth / columns;
              final cardHeight = cardWidth < 145 ? 150 : 138;
              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: cardWidth / cardHeight,
                children: [
                  DbStatCard(
                    title: context.tr('Total Debt'),
                    value: Formatters.amountCompact(txn.totalDebt),
                    caption: context.tr(
                      'Across {count} customers',
                      arguments: {'count': customers.activeCustomers.length},
                    ),
                    icon: Icons.trending_up,
                    accentColor: AppColors.danger,
                    lightColor: AppColors.dangerLight,
                  ),
                  DbStatCard(
                    title: context.tr('Total Paid'),
                    value: Formatters.amountCompact(txn.totalPaid),
                    caption: context.tr('All time'),
                    icon: Icons.check_circle_outline,
                    accentColor: AppColors.success,
                    lightColor: AppColors.successLight,
                  ),
                  DbStatCard(
                    title: context.tr('Remaining'),
                    value: Formatters.amountCompact(txn.remainingBalance),
                    caption: context.tr('Outstanding'),
                    icon: Icons.account_balance_wallet_outlined,
                    accentColor: AppColors.primary,
                    lightColor: AppColors.primaryLight,
                  ),
                  DbStatCard(
                    title: context.tr('Customers'),
                    value: '${customers.activeCustomers.length}',
                    caption: context.tr('Active'),
                    icon: Icons.people_outline,
                    accentColor: AppColors.secondary,
                    lightColor: AppColors.secondaryLight,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Quick Actions
          DbSectionHeaderWidget(title: context.tr('Quick Actions')),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.4,
            children: [
              _QuickAction(
                icon: Icons.person_add_outlined,
                label: context.tr('Add Customer'),
                color: AppColors.primary,
                onTap: () => context.push(AppRoutes.addCustomer),
              ),
              _QuickAction(
                icon: Icons.add_card_outlined,
                label: context.tr('New Debt'),
                color: AppColors.danger,
                onTap: () => context.push(AppRoutes.addDebt),
              ),
              _QuickAction(
                icon: Icons.payments_outlined,
                label: context.tr('Record Payment'),
                color: AppColors.success,
                onTap: () {
                  if (customers.activeCustomers.isNotEmpty) {
                    context.push(
                      '${AppRoutes.recordPayment}?customerId=${customers.activeCustomers.first.id}',
                    );
                  }
                },
              ),
              _QuickAction(
                icon: Icons.bar_chart_outlined,
                label: context.tr('Reports'),
                color: AppColors.secondary,
                onTap: () => context.go(AppRoutes.reports),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Outstanding Customers
          _OutstandingCustomers(customers: customers),
          const SizedBox(height: 24),

          // Recent Activity
          _RecentActivity(txn: txn, customers: customers),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutstandingCustomers extends StatefulWidget {
  final CustomerProvider customers;
  const _OutstandingCustomers({required this.customers});

  @override
  State<_OutstandingCustomers> createState() => _OutstandingCustomersState();
}

class _OutstandingCustomersState extends State<_OutstandingCustomers> {
  final Map<String, int> _balances = {};

  @override
  void initState() {
    super.initState();
    _loadBalances();
  }

  Future<void> _loadBalances() async {
    final txnProvider = context.read<TransactionProvider>();
    for (final c in widget.customers.activeCustomers.take(5)) {
      final b = await txnProvider.getCustomerBalance(c.id);
      if (mounted) setState(() => _balances[c.id] = b);
    }
  }

  @override
  Widget build(BuildContext context) {
    final outstanding = widget.customers.activeCustomers
        .where((c) => (_balances[c.id] ?? 0) > 0)
        .take(5)
        .toList();

    if (outstanding.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DbSectionHeaderWidget(
          title: context.tr('Outstanding Balances'),
          actionLabel: context.tr('See All'),
          onAction: () => context.go(AppRoutes.customers),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: outstanding.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final c = outstanding[i];
              final balance = _balances[c.id] ?? 0;
              return ListTile(
                onTap: () => context.push('${AppRoutes.customers}/${c.id}'),
                leading: CustomerAvatar(initials: c.initials),
                title: Text(
                  c.name,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  c.phone,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DbAmountText(
                      amount: balance,
                      color: AppColors.danger,
                      fontSize: 13,
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RecentActivity extends StatelessWidget {
  final TransactionProvider txn;
  final CustomerProvider customers;

  const _RecentActivity({required this.txn, required this.customers});

  String _customerName(String id) {
    try {
      return customers.customers.firstWhere((c) => c.id == id).name;
    } catch (_) {
      return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final debts = txn.recentDebts;
    final payments = txn.recentPayments;

    if (debts.isEmpty && payments.isEmpty) return const SizedBox.shrink();

    // Merge and sort by date
    final activities = <_Activity>[
      ...debts.map(
        (d) => _Activity(
          icon: Icons.add_card_outlined,
          color: AppColors.danger,
          title: context.tr(
            'Debt recorded for {name}',
            arguments: {'name': _customerName(d.customerId)},
          ),
          amount: d.totalAmount,
          date: d.createdAt,
          isDebt: true,
        ),
      ),
      ...payments.map(
        (p) => _Activity(
          icon: Icons.payments_outlined,
          color: AppColors.success,
          title: context.tr(
            'Payment from {name}',
            arguments: {'name': _customerName(p.customerId)},
          ),
          amount: p.amount,
          date: p.createdAt,
          isDebt: false,
        ),
      ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DbSectionHeaderWidget(title: context.tr('Recent Activity')),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activities.take(6).length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final a = activities[i];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: a.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(a.icon, size: 16, color: a.color),
                ),
                title: Text(
                  a.title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  Formatters.dateTime(a.date),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: DbAmountText(
                  amount: a.amount,
                  color: a.isDebt ? AppColors.danger : AppColors.success,
                  fontSize: 13,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Activity {
  final IconData icon;
  final Color color;
  final String title;
  final int amount;
  final DateTime date;
  final bool isDebt;

  _Activity({
    required this.icon,
    required this.color,
    required this.title,
    required this.amount,
    required this.date,
    required this.isDebt,
  });
}
