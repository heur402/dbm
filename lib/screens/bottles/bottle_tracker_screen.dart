import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/bottle_transaction.dart';
import '../../models/customer.dart';
import '../../providers/bottle_provider.dart';
import '../../providers/customer_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_states.dart';

class BottleTrackerScreen extends StatefulWidget {
  const BottleTrackerScreen({super.key});

  @override
  State<BottleTrackerScreen> createState() => _BottleTrackerScreenState();
}

class _BottleTrackerScreenState extends State<BottleTrackerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  BottleClass? _classification;
  bool _showAllCustomers = false;
  bool _highestFirst = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottleProvider = context.watch<BottleProvider>();
    final customerProvider = context.watch<CustomerProvider>();
    final customers = customerProvider.activeCustomers;
    final visible =
        customers.where((customer) {
          final matchesName = customer.name.toLowerCase().contains(
            _query.toLowerCase(),
          );
          final summary = bottleProvider.summaryForCustomer(customer.id);
          final hasOutstanding = _classification == null
              ? summary.outstanding > 0
              : summary.outstandingFor(_classification!) > 0;
          return matchesName && (_showAllCustomers || hasOutstanding);
        }).toList()..sort((a, b) {
          final aSummary = bottleProvider.summaryForCustomer(a.id);
          final bSummary = bottleProvider.summaryForCustomer(b.id);
          final aCount = _classification == null
              ? aSummary.outstanding
              : aSummary.outstandingFor(_classification!);
          final bCount = _classification == null
              ? bSummary.outstanding
              : bSummary.outstandingFor(_classification!);
          return _highestFirst
              ? bCount.compareTo(aCount)
              : aCount.compareTo(bCount);
        });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('Bottle Tracker')),
        actions: [
          IconButton(
            tooltip: context.tr('Bottle reports'),
            icon: const Icon(Icons.assessment_outlined),
            onPressed: () => context.push(AppRoutes.bottleReports),
          ),
          IconButton(
            tooltip: context.tr('More settings and support'),
            icon: const Icon(Icons.more_horiz),
            onPressed: () => context.go(AppRoutes.more),
          ),
        ],
      ),
      body: bottleProvider.loading || customerProvider.loading
          ? DbLoadingState(message: context.tr('Loading bottle records...'))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: context.tr('Search customers...'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.clear),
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
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<BottleClass?>(
                          initialValue: _classification,
                          decoration: InputDecoration(
                            labelText: context.tr('Bottle class'),
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<BottleClass?>(
                              value: null,
                              child: Text(context.tr('All classes')),
                            ),
                            ...BottleClass.values.map(
                              (bottleClass) => DropdownMenuItem<BottleClass?>(
                                value: bottleClass,
                                child: Text(context.tr(bottleClass.label)),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _classification = value),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: context.tr(
                          _highestFirst
                              ? 'Sort highest outstanding first'
                              : 'Sort lowest outstanding first',
                        ),
                        onPressed: () =>
                            setState(() => _highestFirst = !_highestFirst),
                        icon: Icon(
                          _highestFirst
                              ? Icons.south_rounded
                              : Icons.north_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        context.tr(
                          _highestFirst ? 'Highest first' : 'Lowest first',
                        ),
                      ),
                    ],
                  ),
                ),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(context.tr('Show all customers')),
                  subtitle: Text(
                    context.tr('Includes customers with no bottles due'),
                  ),
                  value: _showAllCustomers,
                  onChanged: (value) =>
                      setState(() => _showAllCustomers = value),
                  dense: true,
                ),
                Expanded(
                  child: visible.isEmpty
                      ? DbEmptyState(
                          icon: Icons.liquor_outlined,
                          title: _showAllCustomers
                              ? 'No customers found'
                              : 'No outstanding bottles',
                          subtitle: _showAllCustomers
                              ? 'Add a customer first, or change your search.'
                              : 'Customers with bottles due will appear here.',
                        )
                      : RefreshIndicator(
                          onRefresh: () async {
                            await Future.wait([
                              bottleProvider.load(),
                              customerProvider.loadAll(),
                            ]);
                          },
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                            itemCount: visible.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, index) => _BottleCustomerCard(
                              customer: visible[index],
                              summary: bottleProvider.summaryForCustomer(
                                visible[index].id,
                              ),
                              onTap: () => context.push(
                                '/bottles/customer/${visible[index].id}',
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('${AppRoutes.bottleMovement}?type=given'),
        icon: const Icon(Icons.add),
        label: Text(context.tr('Give Bottles')),
      ),
    );
  }
}

class _BottleCustomerCard extends StatelessWidget {
  final Customer customer;
  final BottleCustomerSummary summary;
  final VoidCallback onTap;

  const _BottleCustomerCard({
    required this.customer,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                CustomerAvatar(initials: customer.initials),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        summary.latestTransaction == null
                            ? context.tr('No bottle activity')
                            : context.tr(
                                'Last activity {date}',
                                arguments: {
                                  'date': Formatters.date(
                                    summary.latestTransaction!,
                                  ),
                                },
                              ),
                        style: GoogleFonts.inter(
                          fontSize: 12,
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
                      '${summary.outstanding}',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: summary.outstanding > 0
                            ? AppColors.danger
                            : AppColors.success,
                      ),
                    ),
                    const Text('outstanding'),
                  ],
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final bottleClass in BottleClass.values)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _classColor(bottleClass).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${summary.outstandingFor(bottleClass)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _classColor(bottleClass),
                            ),
                          ),
                          Text(
                            bottleClass.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Color _classColor(BottleClass bottleClass) => switch (bottleClass) {
  BottleClass.bralirwa => AppColors.primary,
  BottleClass.skol => AppColors.success,
  BottleClass.unclassified => AppColors.warning,
};
