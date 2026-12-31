import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/bottle_transaction.dart';
import '../../providers/bottle_provider.dart';
import '../../providers/customer_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_states.dart';

class BottleCustomerScreen extends StatelessWidget {
  final String customerId;
  const BottleCustomerScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    final bottleProvider = context.watch<BottleProvider>();
    final customerProvider = context.watch<CustomerProvider>();
    final customer = customerProvider.customers
        .where((customer) => customer.id == customerId)
        .firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(customer?.name ?? context.tr('Bottle Account')),
        actions: [
          IconButton(
            tooltip: context.tr('Bottle reports'),
            icon: const Icon(Icons.assessment_outlined),
            onPressed: () => context.push(
              '${AppRoutes.bottleReports}?customerId=$customerId',
            ),
          ),
        ],
      ),
      body: bottleProvider.loading || customerProvider.loading
          ? DbLoadingState(message: context.tr('Loading bottle account...'))
          : customer == null
          ? const DbErrorState(message: 'Customer not found')
          : _CustomerBottleDetails(
              customerId: customerId,
              customerName: customer.name,
              customerPhone: customer.phone,
              customerInitials: customer.initials,
            ),
      bottomNavigationBar: customer == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push(
                        '${AppRoutes.bottleMovement}?customerId=$customerId&type=returned',
                      ),
                      icon: const Icon(Icons.assignment_return_outlined),
                      label: Text(context.tr('Return Bottles')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(
                        '${AppRoutes.bottleMovement}?customerId=$customerId&type=given',
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(context.tr('Give Bottles')),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CustomerBottleDetails extends StatelessWidget {
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerInitials;

  const _CustomerBottleDetails({
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerInitials,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BottleProvider>();
    final summary = provider.summaryForCustomer(customerId);
    final transactions = provider.transactionsForCustomer(customerId)
      ..sort((a, b) => a.transactionDate.compareTo(b.transactionDate));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CustomerAvatar(initials: customerInitials, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        customerPhone,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${summary.outstanding}',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: summary.outstanding > 0
                            ? AppColors.danger
                            : AppColors.success,
                      ),
                    ),
                    Text(context.tr('Outstanding')),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.tr('Bottle balances'),
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _BalanceRow(
                label: context.tr('Classification'),
                given: context.tr('Given'),
                returned: context.tr('Returned'),
                remaining: context.tr('Remaining'),
                isHeader: true,
              ),
              for (final bottleClass in BottleClass.values)
                _BalanceRow(
                  label: context.tr(bottleClass.label),
                  given: '${summary.balances[bottleClass]?.given ?? 0}',
                  returned: '${summary.balances[bottleClass]?.returned ?? 0}',
                  remaining:
                      '${summary.balances[bottleClass]?.outstanding ?? 0}',
                  color: _classColor(bottleClass),
                ),
              _BalanceRow(
                label: context.tr('Total'),
                given: '${summary.given}',
                returned: '${summary.returned}',
                remaining: '${summary.outstanding}',
                isTotal: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          context.tr('Bottle activity'),
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (transactions.isEmpty)
          const DbEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No bottle activity yet',
            subtitle: 'Recorded bottles and returns will appear here.',
          )
        else
          ...transactions.map(
            (transaction) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          transaction.type == BottleMovementType.given
                              ? Icons.north_east
                              : Icons.south_west,
                          color: transaction.type == BottleMovementType.given
                              ? AppColors.danger
                              : AppColors.success,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr(transaction.type.label),
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          Formatters.dateTime(transaction.transactionDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    for (final item in transaction.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(context.tr(item.bottleClass.label)),
                            ),
                            Text(
                              '${item.quantity}',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                                color:
                                    transaction.type == BottleMovementType.given
                                    ? AppColors.danger
                                    : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (transaction.notes?.isNotEmpty == true) ...[
                      const SizedBox(height: 6),
                      Text(
                        transaction.notes!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BalanceRow extends StatelessWidget {
  final String label;
  final String given;
  final String returned;
  final String remaining;
  final bool isHeader;
  final bool isTotal;
  final Color? color;

  const _BalanceRow({
    required this.label,
    required this.given,
    required this.returned,
    required this.remaining,
    this.isHeader = false,
    this.isTotal = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: isHeader || isTotal ? FontWeight.bold : FontWeight.normal,
      color: color ?? AppColors.textPrimary,
      fontSize: isHeader ? 11 : 13,
    );
    return Container(
      color: isHeader ? AppColors.primaryLight : null,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text(label, style: style)),
          Expanded(
            flex: 2,
            child: Text(given, textAlign: TextAlign.end, style: style),
          ),
          Expanded(
            flex: 2,
            child: Text(returned, textAlign: TextAlign.end, style: style),
          ),
          Expanded(
            flex: 2,
            child: Text(remaining, textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }
}

Color _classColor(BottleClass bottleClass) => switch (bottleClass) {
  BottleClass.bralirwa => AppColors.primary,
  BottleClass.skol => AppColors.success,
  BottleClass.unclassified => AppColors.warning,
};
