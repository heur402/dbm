import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io';

import '../../constants/app_colors.dart';
import '../../database/app_database.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/db_buttons.dart';
import '../../widgets/common/db_text_field.dart';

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
          _SettingsSection(title: 'Business', children: [
            _SettingsTile(
              icon: Icons.store_outlined,
              title: 'Business name',
              value: settings.businessName,
              onTap: () => _editBusinessName(context, settings),
            ),
            const _SettingsTile(
              icon: Icons.payments_outlined,
              title: 'Currency',
              value: 'RWF',
            ),
            const _SettingsTile(
              icon: Icons.language_outlined,
              title: 'Language',
              value: 'English',
            ),
          ]),
          _SettingsSection(title: 'Preferences', children: const [
            _SettingsTile(
              icon: Icons.calendar_today_outlined,
              title: 'Date format',
              value: 'DD MMM YYYY',
            ),
            _SettingsTile(
              icon: Icons.schedule_outlined,
              title: 'Timezone',
              value: 'Africa/Kigali',
            ),
          ]),
          _SettingsSection(title: 'Data management', children: [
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
            const _SettingsTile(
              icon: Icons.archive_outlined,
              title: 'Archive',
              value: 'Manage archived records',
            ),
          ]),
          _SettingsSection(title: 'Support', children: const [
            _SettingsTile(
              icon: Icons.help_outline,
              title: 'Help and instructions',
              value: 'How to use DBM',
            ),
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'About DBM',
              value: 'Version 1.0.0',
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _editBusinessName(
      BuildContext context, SettingsProvider settings) async {
    final controller = TextEditingController(text: settings.businessName);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Business name'),
        content: DbTextField(
          label: 'Business name',
          controller: controller,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await settings.setBusinessName(result);
    }
  }

  Future<void> _confirm(
      BuildContext context, String title, String message) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          DbDangerButton(
            label: 'Continue',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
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
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: children
                  .expand((child) => [
                        child,
                        if (child != children.last)
                          const Divider(height: 1),
                      ])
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
      subtitle: Text(value,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 12)),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    );
  }
}
