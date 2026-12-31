import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/customer.dart';
import '../../providers/customer_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_buttons.dart';
import '../../widgets/common/db_text_field.dart';

class AddCustomerScreen extends StatefulWidget {
  final String? customerId;
  const AddCustomerScreen({super.key, this.customerId});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _loading = false;
  Customer? _existing;

  bool get _isEdit => widget.customerId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final c = await context.read<CustomerProvider>().getById(
      widget.customerId!,
    );
    if (c != null && mounted) {
      setState(() {
        _existing = c;
        _nameCtrl.text = c.name;
        _phoneCtrl.text = c.phone;
        _addressCtrl.text = c.address ?? '';
        _notesCtrl.text = c.notes ?? '';
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final provider = context.read<CustomerProvider>();
      if (_isEdit && _existing != null) {
        await provider.updateCustomer(
          _existing!.copyWith(
            name: _nameCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            address: _addressCtrl.text.trim().isEmpty
                ? null
                : _addressCtrl.text.trim(),
            notes: _notesCtrl.text.trim().isEmpty
                ? null
                : _notesCtrl.text.trim(),
            updatedAt: DateTime.now(),
          ),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.trCurrent('Customer updated successfully')),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        }
      } else {
        final customer = await provider.addCustomer(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim().isEmpty
              ? null
              : _addressCtrl.text.trim(),
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.trCurrent('Customer added successfully')),
              backgroundColor: AppColors.success,
            ),
          );
          context.pushReplacement('${AppRoutes.customers}/${customer.id}');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.tr(_isEdit ? 'Edit Customer' : 'Add Customer'),
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DbTextField(
              label: 'Full Name *',
              hint: 'Enter customer full name',
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.trCurrent('Name is required')
                  : null,
            ),
            const SizedBox(height: 16),
            DbTextField(
              label: 'Phone Number *',
              hint: 'e.g. 0788123456',
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.trCurrent('Phone number is required')
                  : null,
            ),
            const SizedBox(height: 16),
            DbTextField(
              label: 'Address (optional)',
              hint: 'e.g. Kigali, Nyarugenge',
              controller: _addressCtrl,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            DbTextField(
              label: 'Notes (optional)',
              hint: 'Any additional notes...',
              controller: _notesCtrl,
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            DbPrimaryButton(
              label: _isEdit ? 'Update Customer' : 'Save Customer',
              loading: _loading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
