import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../../constants/app_colors.dart';
import '../../models/bottle_transaction.dart';
import '../../models/customer.dart';
import '../../providers/bottle_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/report_service.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_states.dart';

class BottleReportsScreen extends StatefulWidget {
  final String? customerId;
  const BottleReportsScreen({super.key, this.customerId});

  @override
  State<BottleReportsScreen> createState() => _BottleReportsScreenState();
}

class _BottleReportsScreenState extends State<BottleReportsScreen> {
  String _period = 'This month';
  BottleClass? _classification;
  String? _customerId;
  DateTime _customFrom = DateTime.now().subtract(const Duration(days: 30));
  DateTime _customTo = DateTime.now();
  ReportService get _reports =>
      ReportService(language: context.read<SettingsProvider>().language);

  @override
  void initState() {
    super.initState();
    _customerId = widget.customerId;
  }

  @override
  Widget build(BuildContext context) {
    final bottles = context.watch<BottleProvider>();
    final customerProvider = context.watch<CustomerProvider>();
    final customers = customerProvider.activeCustomers;
    final range = _range();
    final rangeTransactions = bottles.transactions
        .where((transaction) {
          final date = transaction.transactionDate;
          final insideRange =
              !date.isBefore(range.$1) && date.isBefore(range.$2);
          final matchesCustomer =
              _customerId == null || transaction.customerId == _customerId;
          final matchesClass =
              _classification == null ||
              transaction.items.any(
                (item) => item.bottleClass == _classification,
              );
          return insideRange && matchesCustomer && matchesClass;
        })
        .map(
          (transaction) => _classification == null
              ? transaction
              : BottleTransaction(
                  id: transaction.id,
                  customerId: transaction.customerId,
                  type: transaction.type,
                  transactionDate: transaction.transactionDate,
                  createdAt: transaction.createdAt,
                  notes: transaction.notes,
                  items: transaction.items
                      .where((item) => item.bottleClass == _classification)
                      .toList(),
                ),
        )
        .toList();
    final customerNames = {
      for (final customer in customers) customer.id: customer.name,
    };
    final currentSummaries = {
      for (final customer in customers)
        customer.id: bottles.summaryForCustomer(customer.id),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('Bottle Reports'))),
      body: bottles.loading || customerProvider.loading
          ? DbLoadingState(message: context.tr('Preparing bottle report...'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _period,
                  decoration: InputDecoration(
                    labelText: context.tr('Reporting period'),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'Today',
                      child: Text(context.tr('Today')),
                    ),
                    DropdownMenuItem(
                      value: 'This week',
                      child: Text(context.tr('This week')),
                    ),
                    DropdownMenuItem(
                      value: 'This month',
                      child: Text(context.tr('This month')),
                    ),
                    DropdownMenuItem(
                      value: 'Custom',
                      child: Text(context.tr('Custom range')),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _period = value);
                  },
                ),
                if (_period == 'Custom') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _pickRangeDate(isFrom: true),
                          child: Text(
                            '${context.tr('From')} ${Formatters.date(_customFrom)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _pickRangeDate(isFrom: false),
                          child: Text(
                            '${context.tr('To')} ${Formatters.date(_customTo)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                DropdownButtonFormField<BottleClass?>(
                  initialValue: _classification,
                  decoration: InputDecoration(
                    labelText: context.tr('Bottle class'),
                  ),
                  items: [
                    DropdownMenuItem<BottleClass?>(
                      value: null,
                      child: Text(context.tr('All classifications')),
                    ),
                    ...BottleClass.values.map(
                      (bottleClass) => DropdownMenuItem<BottleClass?>(
                        value: bottleClass,
                        child: Text(context.tr(bottleClass.label)),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _classification = value),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue:
                      customers.any((customer) => customer.id == _customerId)
                      ? _customerId
                      : null,
                  decoration: InputDecoration(
                    labelText: context.tr('Customer'),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(context.tr('All customers')),
                    ),
                    ...customers.map(
                      (customer) => DropdownMenuItem<String?>(
                        value: customer.id,
                        child: Text(customer.name),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _customerId = value),
                ),
                const SizedBox(height: 16),
                Text(
                  '${context.tr('Summary')} · ${Formatters.date(range.$1)} – ${Formatters.date(range.$2.subtract(const Duration(days: 1)))}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                for (final bottleClass in BottleClass.values)
                  if (_classification == null || _classification == bottleClass)
                    _classSummaryCard(
                      context: context,
                      bottleClass: bottleClass,
                      customers: customers,
                      summaries: currentSummaries,
                      periodTransactions: rangeTransactions,
                      customerFilter: _customerId,
                    ),
                _overallSummaryCard(
                  context: context,
                  customers: customers,
                  summaries: currentSummaries,
                  periodTransactions: rangeTransactions,
                  customerFilter: _customerId,
                ),
                const SizedBox(height: 12),
                Text(
                  '${context.tr('Activity')} (${rangeTransactions.length} ${context.tr('transactions')})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (rangeTransactions.isEmpty)
                  const DbEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No bottle activity in this period',
                  )
                else
                  for (final transaction in rangeTransactions)
                    _transactionTile(context, transaction, customerNames),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _previewReport(
                          range.$1,
                          range.$2,
                          rangeTransactions,
                          customerNames,
                          customers,
                          currentSummaries,
                        ),
                        icon: const Icon(Icons.print_outlined),
                        label: Text(context.tr('Preview / Print PDF')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _saveReport(
                          range.$1,
                          range.$2,
                          rangeTransactions,
                          customerNames,
                          customers,
                          currentSummaries,
                        ),
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: Text(context.tr('Save PDF')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _classSummaryCard({
    required BuildContext context,
    required BottleClass bottleClass,
    required List<Customer> customers,
    required Map<String, BottleCustomerSummary> summaries,
    required List<BottleTransaction> periodTransactions,
    required String? customerFilter,
  }) {
    var givenInPeriod = 0;
    var returnedInPeriod = 0;
    for (final transaction in periodTransactions) {
      for (final item in transaction.items.where(
        (item) => item.bottleClass == bottleClass,
      )) {
        if (transaction.type == BottleMovementType.given) {
          givenInPeriod += item.quantity;
        } else {
          returnedInPeriod += item.quantity;
        }
      }
    }

    final scopedCustomers = customerFilter == null
        ? customers
        : customers.where((customer) => customer.id == customerFilter);
    final outstanding = scopedCustomers.fold<int>(
      0,
      (total, customer) =>
          total + (summaries[customer.id]?.outstandingFor(bottleClass) ?? 0),
    );
    final holdingCustomers = scopedCustomers
        .where(
          (customer) =>
              (summaries[customer.id]?.outstandingFor(bottleClass) ?? 0) > 0,
        )
        .length;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(bottleClass.label),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _reportValue(
                  context: context,
                  label: 'Given in period',
                  value: givenInPeriod,
                ),
                _reportValue(
                  context: context,
                  label: 'Returned',
                  value: returnedInPeriod,
                ),
                _reportValue(
                  context: context,
                  label: 'Outstanding',
                  value: outstanding,
                ),
                _reportValue(
                  context: context,
                  label: 'Customers holding',
                  value: holdingCustomers,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _overallSummaryCard({
    required BuildContext context,
    required List<Customer> customers,
    required Map<String, BottleCustomerSummary> summaries,
    required List<BottleTransaction> periodTransactions,
    required String? customerFilter,
  }) {
    var given = 0;
    var returned = 0;
    for (final transaction in periodTransactions) {
      for (final item in transaction.items) {
        if (_classification != null && item.bottleClass != _classification) {
          continue;
        }
        if (transaction.type == BottleMovementType.given) {
          given += item.quantity;
        } else {
          returned += item.quantity;
        }
      }
    }

    final scopedCustomers = customerFilter == null
        ? customers
        : customers.where((customer) => customer.id == customerFilter);
    final outstanding = scopedCustomers.fold<int>(0, (total, customer) {
      final summary = summaries[customer.id];
      if (summary == null) return total;
      return total +
          (_classification == null
              ? summary.outstanding
              : summary.outstandingFor(_classification!));
    });
    final holdingCustomers = scopedCustomers.where((customer) {
      final summary = summaries[customer.id];
      if (summary == null) return false;
      return _classification == null
          ? summary.outstanding > 0
          : summary.outstandingFor(_classification!) > 0;
    }).length;

    return Card(
      color: AppColors.primaryLight,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Overall totals'),
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _reportValue(
                  context: context,
                  label: 'Given in period',
                  value: given,
                ),
                _reportValue(
                  context: context,
                  label: 'Returned',
                  value: returned,
                ),
                _reportValue(
                  context: context,
                  label: 'Outstanding',
                  value: outstanding,
                ),
                _reportValue(
                  context: context,
                  label: 'Customers holding',
                  value: holdingCustomers,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _transactionTile(
    BuildContext context,
    BottleTransaction transaction,
    Map<String, String> customerNames,
  ) => Card(
    margin: const EdgeInsets.only(bottom: 6),
    child: ListTile(
      leading: Icon(
        transaction.type == BottleMovementType.given
            ? Icons.north_east
            : Icons.south_west,
        color: transaction.type == BottleMovementType.given
            ? AppColors.danger
            : AppColors.success,
      ),
      title: Text(
        customerNames[transaction.customerId] ?? context.tr('Customer'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${context.tr(transaction.type.label)} · ${transaction.items.map((item) => '${context.tr(item.bottleClass.label)}: ${item.quantity}').join(', ')}',
      ),
      trailing: Text(
        Formatters.date(transaction.transactionDate),
        style: const TextStyle(fontSize: 11),
      ),
    ),
  );

  Widget _reportValue({
    required BuildContext context,
    required String label,
    required int value,
  }) => Expanded(
    child: Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(
          context.tr(label),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
      ],
    ),
  );

  (DateTime, DateTime) _range() {
    final now = DateTime.now();
    switch (_period) {
      case 'Today':
        final start = DateTime(now.year, now.month, now.day);
        return (start, start.add(const Duration(days: 1)));
      case 'This week':
        final today = DateTime(now.year, now.month, now.day);
        final start = today.subtract(Duration(days: today.weekday - 1));
        return (start, start.add(const Duration(days: 7)));
      case 'Custom':
        final start = DateTime(
          _customFrom.year,
          _customFrom.month,
          _customFrom.day,
        );
        final end = DateTime(
          _customTo.year,
          _customTo.month,
          _customTo.day,
        ).add(const Duration(days: 1));
        return (start, end);
      default:
        final start = DateTime(now.year, now.month);
        return (start, DateTime(now.year, now.month + 1));
    }
  }

  Future<void> _pickRangeDate({required bool isFrom}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isFrom ? _customFrom : _customTo,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _customFrom = date;
        if (_customTo.isBefore(date)) _customTo = date;
      } else {
        _customTo = date;
        if (_customFrom.isAfter(date)) _customFrom = date;
      }
    });
  }

  Future<void> _previewReport(
    DateTime from,
    DateTime to,
    List<BottleTransaction> transactions,
    Map<String, String> customerNames,
    List<Customer> customers,
    Map<String, BottleCustomerSummary> summaries,
  ) async {
    try {
      final bytes = await _buildPdf(
        from,
        to,
        transactions,
        customerNames,
        customers,
        summaries,
      );
      await Printing.layoutPdf(onLayout: (_) => bytes);
    } catch (error) {
      _showError(
        context.trCurrent(
          'Could not create bottle report: {error}',
          arguments: {'error': error},
        ),
      );
    }
  }

  Future<void> _saveReport(
    DateTime from,
    DateTime to,
    List<BottleTransaction> transactions,
    Map<String, String> customerNames,
    List<Customer> customers,
    Map<String, BottleCustomerSummary> summaries,
  ) async {
    try {
      final bytes = await _buildPdf(
        from,
        to,
        transactions,
        customerNames,
        customers,
        summaries,
      );
      final path = await _reports.savePdf(
        fileName:
            'DBM_bottle_report_${Formatters.dateForFile(from)}_${Formatters.dateForFile(to.subtract(const Duration(days: 1)))}.pdf',
        bytes: bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path == null
                ? context.trCurrent('PDF save was cancelled')
                : context.trCurrent('Bottle report PDF saved.'),
          ),
        ),
      );
    } catch (error) {
      _showError(
        context.trCurrent(
          'Could not save bottle report: {error}',
          arguments: {'error': error},
        ),
      );
    }
  }

  Future<Uint8List> _buildPdf(
    DateTime from,
    DateTime to,
    List<BottleTransaction> transactions,
    Map<String, String> customerNames,
    List<Customer> customers,
    Map<String, BottleCustomerSummary> summaries,
  ) {
    final selectedClasses = _classification == null
        ? BottleClass.values
        : [_classification!];
    final summaryRows = <List<String>>[
      [
        'Class',
        'Given (period)',
        'Returned (period)',
        'Outstanding',
        'Holding',
      ],
    ];
    var totalGiven = 0;
    var totalReturned = 0;
    for (final bottleClass in selectedClasses) {
      var given = 0;
      var returned = 0;
      for (final transaction in transactions) {
        for (final item in transaction.items.where(
          (item) => item.bottleClass == bottleClass,
        )) {
          if (transaction.type == BottleMovementType.given) {
            given += item.quantity;
          } else {
            returned += item.quantity;
          }
        }
      }
      final scopedCustomers = _customerId == null
          ? customers
          : customers.where((customer) => customer.id == _customerId);
      final outstanding = scopedCustomers.fold<int>(
        0,
        (total, customer) =>
            total + (summaries[customer.id]?.outstandingFor(bottleClass) ?? 0),
      );
      final holding = scopedCustomers
          .where(
            (customer) =>
                (summaries[customer.id]?.outstandingFor(bottleClass) ?? 0) > 0,
          )
          .length;
      totalGiven += given;
      totalReturned += returned;
      summaryRows.add([
        bottleClass.label,
        '$given',
        '$returned',
        '$outstanding',
        '$holding',
      ]);
    }
    final scopedCustomers = _customerId == null
        ? customers
        : customers.where((customer) => customer.id == _customerId);
    final totalOutstanding = scopedCustomers.fold<int>(0, (total, customer) {
      final summary = summaries[customer.id];
      if (summary == null) return total;
      return total +
          selectedClasses.fold<int>(
            0,
            (classTotal, bottleClass) =>
                classTotal + summary.outstandingFor(bottleClass),
          );
    });
    final totalHolding = scopedCustomers.where((customer) {
      final summary = summaries[customer.id];
      return summary != null &&
          selectedClasses.any(
            (bottleClass) => summary.outstandingFor(bottleClass) > 0,
          );
    }).length;
    summaryRows.add([
      'Total',
      '$totalGiven',
      '$totalReturned',
      '$totalOutstanding',
      '$totalHolding',
    ]);
    final name = _customerId == null ? null : customerNames[_customerId!];
    final selectedCustomer = _customerId == null
        ? null
        : customers.where((customer) => customer.id == _customerId).firstOrNull;
    final title = name == null
        ? 'Bottle Movement Report'
        : '$name Bottle Statement';
    return _reports.buildBottleReport(
      businessName: context.read<SettingsProvider>().businessName,
      title: title,
      period:
          '${Formatters.date(from)} – ${Formatters.date(to.subtract(const Duration(days: 1)))}',
      summaryRows: summaryRows,
      transactions: transactions,
      customerNames: customerNames,
      customerDetails: selectedCustomer == null
          ? null
          : '${selectedCustomer.name} · ${selectedCustomer.phone}${selectedCustomer.address == null ? '' : ' · ${selectedCustomer.address}'}',
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
