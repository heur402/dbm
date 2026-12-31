import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/tariff.dart';
import '../../providers/tariff_provider.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_buttons.dart';
import '../../widgets/common/db_text_field.dart';

class AddProductScreen extends StatefulWidget {
  final String versionId;
  final String? productId;

  const AddProductScreen({super.key, required this.versionId, this.productId});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _unit = TextEditingController();
  final _price = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tariff = context.read<TariffProvider>();
      if (widget.productId != null) {
        for (final product in tariff.getProducts(widget.versionId)) {
          if (product.id == widget.productId) {
            _name.text = product.name;
            _unit.text = product.unit;
            _price.text = product.pricePerUnit.toString();
            break;
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.productId != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr(isEdit ? 'Edit Product' : 'Add Product')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DbTextField(
              label: 'Product name',
              hint: 'e.g. Sugar',
              controller: _name,
              validator: (value) => value == null || value.trim().isEmpty
                  ? context.tr('Enter a product name')
                  : null,
            ),
            const SizedBox(height: 16),
            DbTextField(
              label: 'Unit',
              hint: 'kg, litre, piece, bag...',
              controller: _unit,
              validator: (value) => value == null || value.trim().isEmpty
                  ? context.tr('Enter a unit')
                  : null,
            ),
            const SizedBox(height: 16),
            DbTextField(
              label: 'Price per unit',
              hint: '0',
              controller: _price,
              keyboardType: TextInputType.number,
              validator: (value) {
                final price = int.tryParse(value ?? '');
                if (price == null || price <= 0)
                  return context.tr('Enter a valid price');
                return null;
              },
              suffix: const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Text('RWF'),
              ),
            ),
            const SizedBox(height: 24),
            DbPrimaryButton(
              label: isEdit ? 'Save Changes' : 'Add Product',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final tariff = context.read<TariffProvider>();
    final price = int.parse(_price.text.trim());
    if (widget.productId == null) {
      await tariff.addProduct(
        versionId: widget.versionId,
        name: _name.text,
        unit: _unit.text,
        pricePerUnit: price,
      );
    } else {
      await tariff.updateProduct(
        Product(
          id: widget.productId!,
          tariffVersionId: widget.versionId,
          name: _name.text.trim(),
          unit: _unit.text.trim(),
          pricePerUnit: price,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}
