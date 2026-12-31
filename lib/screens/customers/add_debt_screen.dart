import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/customer.dart';
import '../../models/debt_transaction.dart';
import '../../models/tariff.dart';
import '../../providers/customer_provider.dart';
import '../../providers/tariff_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_buttons.dart';
import '../../widgets/common/db_misc.dart';
import '../../widgets/common/db_states.dart';
import '../../widgets/common/db_text_field.dart';

class _CartItem {
  final Product product;
  double quantity = 1;
  _CartItem({required this.product});
  int get subtotal => (product.pricePerUnit * quantity).round();
}

class AddDebtScreen extends StatefulWidget {
  final String? customerId;
  const AddDebtScreen({super.key, this.customerId});

  @override
  State<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends State<AddDebtScreen> {
  Customer? _selectedCustomer;
  TariffVersion? _selectedVersion;
  final List<_CartItem> _cart = [];
  final _notesCtrl = TextEditingController();
  final _productSearchCtrl = TextEditingController();
  bool _saving = false;
  String _productQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final tariffProvider = context.read<TariffProvider>();
    await tariffProvider.loadAll();
    if (!mounted) return;
    Customer? selectedCustomer;
    if (widget.customerId != null) {
      selectedCustomer = await context.read<CustomerProvider>().getById(
        widget.customerId!,
      );
    }
    if (!mounted) return;
    setState(() {
      _selectedCustomer = selectedCustomer;
      _selectedVersion = tariffProvider.activeVersion;
    });
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _productSearchCtrl.dispose();
    super.dispose();
  }

  int get _total => _cart.fold(0, (s, i) => s + i.subtotal);

  void _addToCart(Product p) {
    final existing = _cart.where((c) => c.product.id == p.id).firstOrNull;
    if (existing != null) {
      setState(() => existing.quantity += 1);
    } else {
      setState(() => _cart.add(_CartItem(product: p)));
    }
  }

  void _removeFromCart(String productId) {
    setState(() => _cart.removeWhere((c) => c.product.id == productId));
  }

  Future<void> _save() async {
    if (_selectedCustomer == null) {
      _showError('Please select a customer');
      return;
    }
    if (_selectedVersion == null) {
      _showError('Please select a tariff version');
      return;
    }
    if (_cart.isEmpty) {
      _showError('Please add at least one product');
      return;
    }

    final confirm = await DbConfirmDialog.show(
      context,
      title: 'Save Debt',
      message: context.trCurrent(
        'Record debt of {amount} for {name}?',
        arguments: {
          'amount': Formatters.amount(_total),
          'name': _selectedCustomer!.name,
        },
      ),
      confirmLabel: 'Save Debt',
    );
    if (!confirm) return;

    setState(() => _saving = true);
    try {
      final items = _cart
          .map(
            (c) => DebtItem(
              id: '',
              debtTransactionId: '',
              productId: c.product.id,
              productName: c.product.name,
              productUnit: c.product.unit,
              pricePerUnit: c.product.pricePerUnit,
              quantity: c.quantity,
              subtotal: c.subtotal,
            ),
          )
          .toList();

      await context.read<TransactionProvider>().recordDebt(
        customerId: _selectedCustomer!.id,
        tariffVersionId: _selectedVersion!.id,
        tariffVersionNumber: _selectedVersion!.versionNumber,
        items: items,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(context.trCurrent('Debt recorded successfully')),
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

  @override
  Widget build(BuildContext context) {
    final tariffProvider = context.watch<TariffProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.tr('New Debt'),
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      body: tariffProvider.loading
          ? const DbLoadingState()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionLabel(number: '1', title: 'Customer'),
                const SizedBox(height: 8),
                _CustomerSelector(
                  selected: _selectedCustomer,
                  onSelect: (c) => setState(() => _selectedCustomer = c),
                ),
                const SizedBox(height: 20),

                _SectionLabel(number: '2', title: 'Tariff Version'),
                const SizedBox(height: 8),
                _TariffSelector(
                  versions: tariffProvider.versions,
                  selected: _selectedVersion,
                  onSelect: (v) => setState(() => _selectedVersion = v),
                ),
                const SizedBox(height: 20),

                _SectionLabel(number: '3', title: 'Products'),
                const SizedBox(height: 8),
                if (_selectedVersion != null) ...[
                  TextField(
                    controller: _productSearchCtrl,
                    onChanged: (v) => setState(() => _productQuery = v),
                    decoration: InputDecoration(
                      hintText: context.tr('Search for a product...'),
                      prefixIcon: const Icon(
                        Icons.search,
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
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ProductList(
                    products: tariffProvider
                        .getProducts(_selectedVersion!.id)
                        .where(
                          (p) =>
                              _productQuery.isEmpty ||
                              p.name.toLowerCase().contains(
                                _productQuery.toLowerCase(),
                              ),
                        )
                        .toList(),
                    cart: _cart,
                    onAdd: _addToCart,
                    onQuantityChange: (productId, quantity) {
                      setState(() {
                        final item = _cart.firstWhere(
                          (c) => c.product.id == productId,
                        );
                        item.quantity = quantity;
                      });
                    },
                  ),
                ] else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Text(
                      context.tr('Select a tariff version first'),
                      style: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),

                if (_cart.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _SectionLabel(number: '4', title: 'Selected Products'),
                  const SizedBox(height: 8),
                  _CartSummary(
                    cart: _cart,
                    onRemove: _removeFromCart,
                    onQtyChange: (id, qty) {
                      setState(() {
                        final item = _cart.firstWhere(
                          (c) => c.product.id == id,
                        );
                        item.quantity = qty;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(number: '5', title: 'Summary'),
                  const SizedBox(height: 8),
                  _DebtSummary(
                    customer: _selectedCustomer,
                    version: _selectedVersion,
                    cart: _cart,
                    total: _total,
                  ),
                ],

                const SizedBox(height: 16),
                DbTextField(
                  label: 'Notes (optional)',
                  hint: 'Any notes about this debt...',
                  controller: _notesCtrl,
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                DbPrimaryButton(
                  label: 'Save Debt',
                  loading: _saving,
                  onPressed: _save,
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String number;
  final String title;
  const _SectionLabel({required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          context.tr(title),
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _CustomerSelector extends StatelessWidget {
  final Customer? selected;
  final void Function(Customer) onSelect;

  const _CustomerSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    if (selected != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary),
        ),
        child: Row(
          children: [
            CustomerAvatar(initials: selected!.initials, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected!.name,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    selected!.phone,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _showPicker(context),
              child: Text(context.tr('Change')),
            ),
          ],
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: () => _showPicker(context),
      icon: const Icon(Icons.person_search_outlined),
      label: Text(context.tr('Select Customer')),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.divider),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CustomerPickerSheet(onSelect: onSelect),
    );
  }
}

class _CustomerPickerSheet extends StatefulWidget {
  final void Function(Customer) onSelect;
  const _CustomerPickerSheet({required this.onSelect});

  @override
  State<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<_CustomerPickerSheet> {
  final _ctrl = TextEditingController();
  List<Customer>? _results;

  @override
  void initState() {
    super.initState();
    _results = context.read<CustomerProvider>().activeCustomers;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, scrollCtrl) => Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _ctrl,
              autofocus: true,
              onChanged: (q) async {
                final r = await context.read<CustomerProvider>().search(q);
                if (mounted) setState(() => _results = r);
              },
              decoration: InputDecoration(
                hintText: context.tr('Search customer...'),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.background,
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
                  vertical: 12,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollCtrl,
              itemCount: _results?.length ?? 0,
              itemBuilder: (_, i) {
                final c = _results![i];
                return ListTile(
                  leading: CustomerAvatar(initials: c.initials, size: 36),
                  title: Text(
                    c.name,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(c.phone),
                  onTap: () {
                    widget.onSelect(c);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TariffSelector extends StatelessWidget {
  final List<TariffVersion> versions;
  final TariffVersion? selected;
  final void Function(TariffVersion) onSelect;

  const _TariffSelector({
    required this.versions,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (versions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warningLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.warning),
        ),
        child: Text(
          context.tr(
            'No tariff versions available. Create one in the Tariffs tab.',
          ),
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.warning),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: versions.map((v) {
          final isSelected = selected?.id == v.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.divider,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      context.tr(
                        'Version {number}',
                        arguments: {'number': v.versionNumber},
                      ),
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (v.isActive)
                      Text(
                        context.tr('Active'),
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white70
                              : AppColors.success,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  final List<Product> products;
  final List<_CartItem> cart;
  final void Function(Product) onAdd;
  final void Function(String, double) onQuantityChange;

  const _ProductList({
    required this.products,
    required this.cart,
    required this.onAdd,
    required this.onQuantityChange,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Text(
          context.tr('No products found'),
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
      );
    }
    return Column(
      children: products.map((p) {
        final inCart = cart.where((c) => c.product.id == p.id).firstOrNull;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: inCart != null ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${Formatters.amount(p.pricePerUnit)} / ${p.unit}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (inCart != null)
                Row(
                  children: [
                    _QtyButton(
                      icon: Icons.remove,
                      onTap: () {
                        if (inCart.quantity > 1) {
                          onQuantityChange(
                            inCart.product.id,
                            inCart.quantity - 1,
                          );
                        }
                      },
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${inCart.quantity}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    _QtyButton(
                      icon: Icons.add,
                      onTap: () {
                        onQuantityChange(
                          inCart.product.id,
                          inCart.quantity + 1,
                        );
                      },
                    ),
                  ],
                )
              else
                GestureDetector(
                  onTap: () => onAdd(p),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, size: 18, color: Colors.white),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final List<_CartItem> cart;
  final void Function(String) onRemove;
  final void Function(String, double) onQtyChange;

  const _CartSummary({
    required this.cart,
    required this.onRemove,
    required this.onQtyChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: cart
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${Formatters.amountCompact(item.product.pricePerUnit)} × ${item.quantity} ${item.product.unit}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DbAmountText(amount: item.subtotal, fontSize: 13),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => onRemove(item.product.id),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _DebtSummary extends StatelessWidget {
  final Customer? customer;
  final TariffVersion? version;
  final List<_CartItem> cart;
  final int total;

  const _DebtSummary({
    required this.customer,
    required this.version,
    required this.cart,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (customer != null)
            Text(
              context.tr(
                'Customer: {name}',
                arguments: {'name': customer!.name},
              ),
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          if (version != null)
            Text(
              context.tr(
                'Tariff: Version {number}',
                arguments: {'number': version!.versionNumber},
              ),
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          const SizedBox(height: 8),
          ...cart.map(
            (c) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${c.product.name}: ${c.quantity} ${c.product.unit} × ${Formatters.amountCompact(c.product.pricePerUnit)}',
                      style: GoogleFonts.inter(fontSize: 13),
                    ),
                  ),
                  Text(
                    Formatters.amountCompact(c.subtotal),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('TOTAL'),
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                Formatters.amount(total),
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
