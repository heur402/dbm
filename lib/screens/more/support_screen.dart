import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../constants/app_colors.dart';
import '../../routes/app_router.dart';
import '../../utils/localizations.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topics = <_HelpTopic>[
      const _HelpTopic(
        'Getting Started',
        Icons.dashboard_outlined,
        'Open DBM, navigate the dashboard, and understand totals.',
      ),
      const _HelpTopic(
        'Managing Customers',
        Icons.people_outline,
        'Add, edit, view, and manage customer records.',
      ),
      const _HelpTopic(
        'Managing Tariffs',
        Icons.local_offer_outlined,
        'Create and manage product or service tariffs.',
      ),
      const _HelpTopic(
        'Recording New Debts',
        Icons.add_card_outlined,
        'Select a customer, add products, quantities, and save.',
      ),
      const _HelpTopic(
        'Recording Payments',
        Icons.payments_outlined,
        'Record payments and understand balances.',
      ),
      const _HelpTopic(
        'Understanding Reports',
        Icons.bar_chart_outlined,
        'Review daily totals and customer statements.',
      ),
      const _HelpTopic(
        'Generating PDF Documents',
        Icons.picture_as_pdf_outlined,
        'Preview, save, print, and share documents.',
      ),
      const _HelpTopic(
        'Managing Archived Records',
        Icons.archive_outlined,
        'Restore or permanently delete archived records.',
      ),
      const _HelpTopic(
        'Tracking Bottles',
        Icons.liquor_outlined,
        'Record bottles given to customers and track returns.',
      ),
      const _HelpTopic(
        'Data Management and Backup',
        Icons.backup_outlined,
        'Create backups and restore local data safely.',
      ),
      const _HelpTopic(
        'Application Settings',
        Icons.settings_outlined,
        'Configure the business name and preferences.',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('Help and Instructions'))),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: topics.length,
        itemBuilder: (_, index) {
          final topic = topics[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(topic.icon, color: AppColors.primary),
                ),
                title: Text(
                  context.tr(topic.title),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(context.tr(topic.summary)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(
                  '${AppRoutes.supportTopic}?title=${Uri.encodeComponent(topic.title)}',
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SupportTopicScreen extends StatelessWidget {
  final String title;
  const SupportTopicScreen({super.key, required this.title});

  static const Map<String, List<String>> _instructions = {
    'Getting Started': [
      'Open DBM and wait for your dashboard to load.',
      'Use the bottom navigation to open Home, Customers, Tariffs, Reports, or More.',
      'Use the dashboard cards to see debt, payment, outstanding, and customer totals.',
    ],
    'Managing Customers': [
      'Open Customers and tap the person-add button.',
      'Enter the customer name and phone number.',
      'Open a customer to view, edit, add debts, record payments, or archive their record.',
    ],
    'Managing Tariffs': [
      'Open Tariffs to view the active tariff and products.',
      'Tap Add product to add a product or service and set its price.',
      'Use Create New Version to keep older prices while preparing a new tariff.',
    ],
    'Recording New Debts': [
      'Open a customer account or tap New Debt.',
      'Select the customer and the tariff version.',
      'Tap add beside products, then use plus or minus to change quantities.',
      'Review the total and tap Save Debt.',
    ],
    'Recording Payments': [
      'Open the customer account and tap Payment.',
      'Enter the amount and optional payment details.',
      'Confirm the payment; the balance and dashboard update automatically.',
    ],
    'Understanding Reports': [
      'Open Reports and choose a daily report date.',
      'Review debt totals, payments received, and transaction references.',
      'For a customer statement, select the customer and date range.',
    ],
    'Generating PDF Documents': [
      'Open the tariff, report, or customer statement screen.',
      'Tap the PDF or Print action and preview the document.',
      'Use Android print services to print or use Save to Documents.',
      'Share the PDF using the Android share menu when available.',
    ],
    'Managing Archived Records': [
      'Open More, then choose Archived records.',
      'Review customers, debts, or payments in their tabs.',
      'Tap restore to return a record to its original section.',
      'Permanent deletion requires confirmation and cannot be undone.',
    ],
    'Tracking Bottles': [
      'Open Bottles from the bottom navigation or the bottle shortcut on Home.',
      'Tap Give Bottles, choose a customer, then enter quantities by bottle class.',
      'Open a customer to review their bottle balances and activity history.',
      'Tap Return Bottles and enter the returned quantities. DBM prevents returning more than is owed.',
      'Open Bottle Reports to filter by date, class, or customer, then preview or save a PDF.',
    ],
    'Data Management and Backup': [
      'Open More and choose Backup to create a shareable database backup.',
      'Store the backup in a safe place.',
      'Use Restore only when you intend to replace current local data.',
    ],
    'Application Settings': [
      'Open More to view business settings.',
      'Tap Business name to update the name printed on documents.',
      'Review archive and support options from the same screen.',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final steps =
        _instructions[title] ??
        const <String>['Select a topic from Help and Instructions.'];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr(title))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < steps.length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              context.tr(steps[i]),
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (i != steps.length - 1) const SizedBox(height: 18),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpTopic {
  final String title;
  final IconData icon;
  final String summary;

  const _HelpTopic(this.title, this.icon, this.summary);
}
