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
import '../../utils/localizations.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_states.dart';
import '../../widgets/common/db_text_field.dart';

class BottleMovementScreen extends StatefulWidget {
  final String? customerId;
  final BottleMovementType type;

  const BottleMovementScreen({super.key, required this.type, this.customerId});

  @override
  State<BottleMovementScreen> createState() => _BottleMovementScreenState();
}

class _BottleMovementScreenState extends State<BottleMovementScreen> {
  Customer? _customer;
  final List<_BottleEntry> _entries = [_BottleEntry()];
  final TextEditingController _notesController = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;
  bool _confirming = false;
  bool _loadingCustomer = false;
  String? _error;

  bool get _isReturn => widget.type == BottleMovementType.returned;

  @override
  void initState() {
    super.initState();
    if (widget.customerId != null) _loadCustomer(widget.customerId!);
  }

  Future<void> _loadCustomer(String id) async {
    if (mounted) setState(() => _loadingCustomer = true);
    final customer = await context.read<CustomerProvider>().getById(id);
    if (mounted) {
      setState(() {
        _customer = customer;
        _loadingCustomer = false;
      });
    }
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.dispose();
    }
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottles = context.watch<BottleProvider>();
    final customers = context.watch<CustomerProvider>();
    final currentSummary = _customer == null
        ? null
        : bottles.summaryForCustomer(_customer!.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr(_isReturn ? 'Return Bottles' : 'Give Bottles')),
      ),
      body:
          customers.loading ||
              _loadingCustomer ||
              (_isReturn && bottles.loading)
          ? DbLoadingState(message: context.tr('Preparing bottle movement...'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  context.tr(
                    _isReturn ? 'Record bottles returned by a customer.' : 'Record the bottle classes and quantities given to a customer.',
                  ),
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                _CustomerField(
                  customer: _customer,
                  enabled: widget.customerId == null && !_isReturn,
                  loading: _loadingCustomer,
                  onTap: widget.customerId == null && !_isReturn
                      ? () => _chooseCustomer(customers.activeCustomers)
                      : null,
                ),
                if (widget.customerId != null &&
                    !_loadingCustomer &&
                    _customer == null)
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      context.tr(
                        'This customer could not be found. Return to the bottle list and select an active customer.',
                      ),
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
                if (widget.customerId == null && !_isReturn)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _saving || _confirming ? null : _addCustomer,
                      icon: const Icon(Icons.person_add_alt_1, size: 18),
                      label: Text(context.tr('Add a customer')),
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var index = 0; index < _entries.length; index++)
                        _entryCard(index, currentSummary),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: OutlinedButton.icon(
                          onPressed: _saving || _confirming ? null : _addEntry,
                          icon: const Icon(Icons.add),
                          label: Text(context.tr('Add Another Bottle Class')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(context.tr('Transaction date')),
                    subtitle: Text(
                      '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(height: 16),
                DbTextField(
                  label: 'Notes (optional)',
                  hint: 'Add a short note',
                  controller: _notesController,
                  maxLines: 2,
                ),
                if (currentSummary != null) ...[
                  const SizedBox(height: 16),
                  _returnSummary(currentSummary),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    context.tr(_error!),
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _saving || _confirming ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(_isReturn ? Icons.assignment_return : Icons.add),
                    label: Text(
                      context.tr(
                        _isReturn ? 'Confirm Return' : 'Confirm Bottles Given',
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _entryCard(int index, BottleCustomerSummary? summary) {
    final entry = _entries[index];
    final available = summary?.outstandingFor(entry.bottleClass) ?? 0;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<BottleClass>(
                  initialValue: entry.bottleClass,
                  decoration: InputDecoration(
                    labelText: context.tr('Bottle class'),
                    isDense: true,
                  ),
                  items: BottleClass.values
                      .map(
                        (bottleClass) => DropdownMenuItem(
                          value: bottleClass,
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 5,
                                backgroundColor: _classColor(bottleClass),
                              ),
                              const SizedBox(width: 8),
                              Text(context.tr(bottleClass.label)),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving || _confirming
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => entry.bottleClass = value);
                          }
                        },
                ),
              ),
              if (_entries.length > 1)
                IconButton(
                  tooltip: context.tr('Remove bottle class'),
                  onPressed: _saving || _confirming
                      ? null
                      : () => _removeEntry(index),
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: AppColors.danger,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: entry.quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.tr('Number of bottles'),
              helperText: _isReturn
                  ? '${context.tr('Outstanding in this class')}: $available'
                  : null,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _returnSummary(BottleCustomerSummary summary) => Card(
    margin: EdgeInsets.zero,
    color: AppColors.primaryLight,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Current bottles outstanding'),
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final bottleClass in BottleClass.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text(context.tr(bottleClass.label))),
                  Text('${summary.outstandingFor(bottleClass)}'),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Future<void> _chooseCustomer(List<Customer> customers) async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (_) => _CustomerPickerDialog(customers: customers),
    );
    if (customer != null && mounted) setState(() => _customer = customer);
  }

  Future<void> _addCustomer() async {
    await context.push(AppRoutes.customers);
    if (!mounted) return;
    final provider = context.read<CustomerProvider>();
    await provider.loadAll();
    if (mounted) await _chooseCustomer(provider.activeCustomers);
  }

  void _addEntry() => setState(() => _entries.add(_BottleEntry()));

  void _removeEntry(int index) {
    final entry = _entries.removeAt(index);
    entry.dispose();
    setState(() {});
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date != null && mounted) {
      setState(() {
        _date = DateTime(
          date.year,
          date.month,
          date.day,
          _date.hour,
          _date.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (_saving || _confirming) return;
    if (_customer == null) {
      setState(() => _error = 'Choose a customer first.');
      return;
    }

    final items = <BottleTransactionItem>[];
    for (final entry in _entries) {
      final quantityText = entry.quantityController.text.trim();
      if (quantityText.isEmpty) continue;
      final quantity = int.tryParse(quantityText);
      if (quantity == null || quantity <= 0) {
        setState(
          () => _error = 'Every quantity must be a positive whole number.',
        );
        return;
      }
      items.add(
        BottleTransactionItem(
          bottleClass: entry.bottleClass,
          quantity: quantity,
        ),
      );
    }
    if (items.isEmpty) {
      setState(
        () => _error = 'Enter a quantity for at least one bottle class.',
      );
      return;
    }

    final totals = <BottleClass, int>{};
    for (final item in items) {
      totals.update(
        item.bottleClass,
        (quantity) => quantity + item.quantity,
        ifAbsent: () => item.quantity,
      );
    }
    if (_isReturn) {
      final summary = context.read<BottleProvider>().summaryForCustomer(
        _customer!.id,
      );
      for (final entry in totals.entries) {
        if (entry.value > summary.outstandingFor(entry.key)) {
          setState(() {
            _error =
                'Only ${summary.outstandingFor(entry.key)} ${entry.key.label} bottles are outstanding.';
          });
          return;
        }
      }
    }

    final description = totals.entries
        .map((entry) => '${entry.key.label}: ${entry.value}')
        .join('\n');
    setState(() {
      _error = null;
      _confirming = true;
    });
    final confirmed = await DbConfirmDialog.show(
      context,
      title: context.trCurrent(
        _isReturn ? 'Confirm bottle return' : 'Confirm bottles given',
      ),
      message: '${_customer!.name}\n\n$description',
      confirmLabel: _isReturn ? 'Confirm Return' : 'Confirm',
    );
    if (!confirmed || !mounted) {
      if (mounted) setState(() => _confirming = false);
      return;
    }

    setState(() {
      _error = null;
      _confirming = false;
      _saving = true;
    });
    try {
      final provider = context.read<BottleProvider>();
      if (_isReturn) {
        await provider.recordReturned(
          customerId: _customer!.id,
          date: _date,
          items: items,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );
      } else {
        await provider.recordGiven(
          customerId: _customer!.id,
          date: _date,
          items: items,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.trCurrent(
              _isReturn ? 'Bottle return recorded.' : 'Bottles given recorded.',
            ),
          ),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _BottleEntry {
  BottleClass bottleClass = BottleClass.bralirwa;
  final TextEditingController quantityController = TextEditingController();

  void dispose() => quantityController.dispose();
}

Color _classColor(BottleClass bottleClass) => switch (bottleClass) {
  BottleClass.bralirwa => AppColors.primary,
  BottleClass.skol => AppColors.success,
  BottleClass.unclassified => AppColors.warning,
};

class _CustomerField extends StatelessWidget {
  final Customer? customer;
  final bool enabled;
  final bool loading;
  final VoidCallback? onTap;

  const _CustomerField({
    required this.customer,
    required this.enabled,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ListTile(
      onTap: onTap,
      leading: Icon(
        customer == null ? Icons.person_search_outlined : Icons.person_outline,
        color: AppColors.primary,
      ),
      title: Text(customer?.name ?? context.tr('Select a customer')),
      subtitle: Text(
        customer?.phone ?? context.tr('Choose from saved DBM customers'),
      ),
      trailing: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : enabled
          ? const Icon(Icons.chevron_right)
          : null,
    ),
  );
}

class _CustomerPickerDialog extends StatefulWidget {
  final List<Customer> customers;
  const _CustomerPickerDialog({required this.customers});

  @override
  State<_CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<_CustomerPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final customers = widget.customers
        .where(
          (customer) =>
              customer.name.toLowerCase().contains(_query.toLowerCase()) ||
              customer.phone.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return AlertDialog(
      title: Text(context.tr('Select customer')),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: context.tr('Search name or phone'),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: customers.isEmpty
                  ? Center(child: Text(context.tr('No customers found.')))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: customers.length,
                      itemBuilder: (_, index) {
                        final customer = customers[index];
                        return ListTile(
                          leading: CustomerAvatar(initials: customer.initials),
                          title: Text(customer.name),
                          subtitle: Text(customer.phone),
                          onTap: () => Navigator.pop(context, customer),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
      ],
    );
  }
}
