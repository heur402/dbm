import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import 'dart:io';

import '../../constants/app_colors.dart';
import '../../database/app_database.dart';
import '../../providers/settings_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/tariff_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/common/db_text_field.dart';
import '../../routes/app_router.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SettingsSection(
            title: 'Business',
            children: [
              _SettingsTile(
                icon: Icons.store_outlined,
                title: 'Business name',
                value: settings.businessName,
                onTap: () => _editBusinessName(context, settings),
              ),
              _SettingsTile(
                icon: Icons.payments_outlined,
                title: 'Currency',
                value: 'RWF',
                onTap: () => _showInfo(
                  context,
                  'Currency',
                  'DBM currently records and displays all amounts in Rwandan francs (RWF).',
                ),
              ),
              _SettingsTile(
                icon: Icons.language_outlined,
                title: 'Language',
                value: 'English',
                onTap: () => _showInfo(
                  context,
                  'Language',
                  'English is the language currently available in DBM.',
                ),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Preferences',
            children: [
              _SettingsTile(
                icon: Icons.calendar_today_outlined,
                title: 'Date format',
                value: _dateFormatLabel(settings.dateFormat),
                onTap: () => _selectDateFormat(context, settings),
              ),
              _SettingsTile(
                icon: Icons.schedule_outlined,
                title: 'Timezone',
                value: 'Device time (Kigali)',
                onTap: () => _showInfo(
                  context,
                  'Timezone',
                  'Dates use your device local time. Set your device timezone to Africa/Kigali for Kigali business time.',
                ),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Data management',
            children: [
              _SettingsTile(
                icon: Icons.backup_outlined,
                title: 'Backup',
                value: 'Create local backup',
                onTap: () => _backup(context),
              ),
              _SettingsTile(
                icon: Icons.restore_outlined,
                title: 'Restore',
                value: 'Restore backup',
                onTap: () => _restore(context),
              ),
              _SettingsTile(
                icon: Icons.archive_outlined,
                title: 'Archive',
                value: 'Manage archived records',
                onTap: () => context.push(AppRoutes.archivedRecords),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Support',
            children: [
              _SettingsTile(
                icon: Icons.help_outline,
                title: 'Help and instructions',
                value: 'How to use DBM',
                onTap: () => context.push(AppRoutes.support),
              ),
              _SettingsTile(
                icon: Icons.info_outline,
                title: 'About DBM',
                value: 'Version 1.0.0',
                onTap: () => _showInfo(
                  context,
                  'About DBM',
                  'DBM is an offline-first debt management system. Version 1.0.0',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editBusinessName(
    BuildContext context,
    SettingsProvider settings,
  ) async {
    final controller = TextEditingController(text: settings.businessName);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Business name'),
        content: DbTextField(label: 'Business name', controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await settings.setBusinessName(result);
    }
  }

  String _dateFormatLabel(String pattern) {
    switch (pattern) {
      case 'yyyy-MM-dd':
        return 'YYYY-MM-DD';
      default:
        return 'DD MMM YYYY';
    }
  }

  Future<void> _selectDateFormat(
    BuildContext context,
    SettingsProvider settings,
  ) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Date format'),
        children: [
          for (final option in const {
            'dd MMM yyyy': 'DD MMM YYYY  (30 Dec 2026)',
            'yyyy-MM-dd': 'YYYY-MM-DD  (2026-12-30)',
          }.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, option.key),
              child: Row(
                children: [
                  Expanded(child: Text(option.value)),
                  if (settings.dateFormat == option.key)
                    const Icon(Icons.check, color: AppColors.primary),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected != null) await settings.setDateFormat(selected);
  }

  Future<void> _showInfo(BuildContext context, String title, String message) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );

  Future<void> _backup(BuildContext context) async {
    try {
      final db = await AppDatabase.instance.database;
      await db.rawQuery('PRAGMA wal_checkpoint(FULL)');
      await AppDatabase.instance.close();
      final dbPath = p.join(await getDatabasesPath(), 'dbm.db');
      final backupDirectory = await getApplicationDocumentsDirectory();
      final backupPath = p.join(
        backupDirectory.path,
        'dbm_backup_${DateTime.now().millisecondsSinceEpoch}.db',
      );
      await File(dbPath).copy(backupPath);
      if (!context.mounted) return;
      await SharePlus.instance.share(
        ShareParams(files: [XFile(backupPath)], text: 'DBM database backup'),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Backup failed: $error')));
    } finally {
      await AppDatabase.instance.database;
    }
  }

  Future<void> _restore(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore backup'),
        content: const Text('Restoring replaces all current local DBM data.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final result = await FilePicker.pickFiles(type: FileType.any);
      if (result.isEmpty || result.single.path == null) return;
      await AppDatabase.instance.close();
      final dbPath = p.join(await getDatabasesPath(), 'dbm.db');
      await File(dbPath).writeAsBytes(
        await File(result.single.path!).readAsBytes(),
        flush: true,
      );
      await AppDatabase.instance.database;
      if (!context.mounted) return;
      await Future.wait([
        context.read<CustomerProvider>().loadAll(),
        context.read<TariffProvider>().loadAll(),
        context.read<TransactionProvider>().loadSummary(),
      ]);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup restored successfully')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Restore failed: $error')));
    }
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: children
                  .expand(
                    (child) => [
                      child,
                      if (child != children.last) const Divider(height: 1),
                    ],
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(
        value,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    );
  }
}
