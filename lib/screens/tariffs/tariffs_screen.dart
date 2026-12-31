import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../providers/tariff_provider.dart';
import '../../routes/app_router.dart';
import '../../providers/settings_provider.dart';
import '../../services/report_service.dart';
import '../../utils/formatters.dart';
import '../../utils/localizations.dart';
import '../../widgets/common/db_buttons.dart';
import '../../widgets/common/db_states.dart';

class TariffsScreen extends StatefulWidget {
  const TariffsScreen({super.key});

  @override
  State<TariffsScreen> createState() => _TariffsScreenState();
}

class _TariffsScreenState extends State<TariffsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TariffProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tariff = context.watch<TariffProvider>();
    final active = tariff.activeVersion;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('Tariffs')),
        actions: [
          if (active != null)
            PopupMenuButton<String>(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              tooltip: 'PDF',
              onSelected: (value) {
                if (value == 'preview') _previewTariff(context);
                if (value == 'save') _saveTariff(context);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'preview',
                  child: Text('Preview and Print'),
                ),
                PopupMenuItem(value: 'save', child: Text('Save PDF')),
              ],
            ),
          IconButton(
            tooltip: context.tr('Create tariff version'),
            onPressed: () => _createVersion(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: tariff.loading
          ? const DbLoadingState()
          : RefreshIndicator(
              onRefresh: tariff.loadAll,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (active == null)
                    const DbEmptyState(
                      icon: Icons.local_offer_outlined,
                      title: 'No tariff yet',
                      subtitle: 'Create your first tariff version.',
                    )
                  else ...[
                    _ActiveTariffCard(
                      version: active,
                      productCount: tariff.getProducts(active.id).length,
                      onCreateVersion: () => _createVersion(context),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.tr('Products'),
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => context.push(
                            '${AppRoutes.addProduct}?versionId=${active.id}',
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(context.tr('Add product')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...tariff
                        .getProducts(active.id)
                        .map(
                          (product) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.secondaryLight,
                                child: Icon(
                                  Icons.inventory_2_outlined,
                                  color: AppColors.secondary,
                                ),
                              ),
                              title: Text(
                                product.name,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(product.unit),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    Formatters.amount(product.pricePerUnit),
                                    style: GoogleFonts.inter(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                              onTap: () => context.push(
                                '${AppRoutes.editProduct}?versionId=${active.id}&productId=${product.id}',
                              ),
                            ),
                          ),
                        ),
                    if (tariff.getProducts(active.id).isEmpty)
                      const DbEmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'No products',
                        subtitle: 'Add products to this tariff.',
                      ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    context.tr('Version history'),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...tariff.versions
                      .where((v) => v.id != active?.id)
                      .map(
                        (version) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ExpansionTile(
                            leading: const Icon(
                              Icons.history,
                              color: AppColors.textSecondary,
                            ),
                            title: Text(
                              context.tr(
                                'Tariff v{number}',
                                arguments: {'number': version.versionNumber},
                              ),
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${Formatters.date(version.createdAt)} · ${tariff.getProducts(version.id).length} ${context.tr('Products')} · ${context.tr('Previous prices')}',
                            ),
                            children: [
                              if (tariff.getProducts(version.id).isEmpty)
                                ListTile(
                                  title: Text(
                                    context.tr('No products in this version'),
                                  ),
                                )
                              else
                                ...tariff
                                    .getProducts(version.id)
                                    .map(
                                      (product) => ListTile(
                                        dense: true,
                                        title: Text(product.name),
                                        subtitle: Text(product.unit),
                                        trailing: Text(
                                          Formatters.amount(
                                            product.pricePerUnit,
                                          ),
                                          style: GoogleFonts.inter(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
    );
  }

  Future<void> _createVersion(BuildContext context) async {
    await context.read<TariffProvider>().createNewVersion();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.trCurrent('New tariff version created'))),
    );
  }

  Future<void> _previewTariff(BuildContext context) async {
    final tariff = context.read<TariffProvider>();
    final active = tariff.activeVersion;
    if (active == null) return;
    try {
      await ReportService(language: context.read<SettingsProvider>().language)
          .previewTariff(
            businessName: context.read<SettingsProvider>().businessName,
            version: active,
            products: tariff.getProducts(active.id),
          );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.trCurrent(
              'Could not generate PDF: {error}',
              arguments: {'error': error},
            ),
          ),
        ),
      );
    }
  }

  Future<void> _saveTariff(BuildContext context) async {
    final tariff = context.read<TariffProvider>();
    final active = tariff.activeVersion;
    if (active == null) return;
    try {
      final bytes =
          await ReportService(
            language: context.read<SettingsProvider>().language,
          ).buildTariff(
            businessName: context.read<SettingsProvider>().businessName,
            version: active,
            products: tariff.getProducts(active.id),
          );
      final path = await ReportService().savePdf(
        fileName: 'DBM_tariff_v${active.versionNumber}.pdf',
        bytes: bytes,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path == null
                ? context.trCurrent('PDF save was cancelled')
                : context.trCurrent('Tariff PDF saved successfully'),
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.trCurrent(
              'Could not save PDF: {error}',
              arguments: {'error': error},
            ),
          ),
        ),
      );
    }
  }
}

class _ActiveTariffCard extends StatelessWidget {
  final dynamic version;
  final int productCount;
  final VoidCallback onCreateVersion;

  const _ActiveTariffCard({
    required this.version,
    required this.productCount,
    required this.onCreateVersion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_offer_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(
                        'Tariff v{number}',
                        arguments: {'number': version.versionNumber},
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${context.tr('Active')} · $productCount ${context.tr('Products')}',
                      style: GoogleFonts.inter(
                        color: AppColors.success,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${context.tr('Created')} ${Formatters.date(version.createdAt)}',
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          DbPrimaryButton(
            label: 'Create New Version',
            onPressed: onCreateVersion,
          ),
        ],
      ),
    );
  }
}
