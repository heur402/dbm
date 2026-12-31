import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import '../models/customer.dart';
import '../models/debt_transaction.dart';
import '../models/payment.dart';
import '../models/bottle_transaction.dart';
import '../utils/formatters.dart';
import '../utils/localizations.dart';
import '../models/tariff.dart';

class ReportService {
  ReportService({this.language = 'en'});

  final String language;

  String _t(String value) =>
      DbLocalizations.translate(value, language: language);

  Future<pw.MemoryImage> _loadLogo() async {
    final image = await rootBundle.load('assets/branding/dbm_logo.png');
    return pw.MemoryImage(
      image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes),
    );
  }

  Future<String?> savePdf({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final uri = await FilePicker.saveFile(
      dialogTitle: _t('Save DBM PDF'),
      fileName: fileName,
      mimeType: 'application/pdf',
      bytes: bytes,
    );
    return uri?.toString();
  }

  pw.Widget _brandHeader(
    String businessName,
    String title,
    pw.MemoryImage logo,
  ) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Image(logo, width: 64, height: 64, fit: pw.BoxFit.contain),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  businessName,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  _t(title),
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  '${_t('Generated')}: ${Formatters.dateTime(DateTime.now())}',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      pw.Divider(thickness: 1),
    ],
  );

  pw.Widget _table(List<List<String>> rows) => pw.Table.fromTextArray(
    headers: rows.first.map(_t).toList(),
    data: rows.skip(1).map((row) => row.map(_t).toList()).toList(),
    headerStyle: pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    ),
    headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
    cellPadding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 6),
    border: pw.TableBorder.all(color: PdfColors.grey300),
    cellAlignments: {
      for (var i = 0; i < rows.first.length; i++)
        i: i == rows.first.length - 1
            ? pw.Alignment.centerRight
            : pw.Alignment.centerLeft,
    },
  );

  Future<void> previewDaily({
    required String businessName,
    required DateTime date,
    required List<DebtTransaction> debts,
    required List<Payment> payments,
  }) async {
    final logo = await _loadLogo();
    final pdf = pw.Document();
    final debtTotal = debts.fold<int>(0, (sum, item) => sum + item.totalAmount);
    final paidTotal = payments.fold<int>(0, (sum, item) => sum + item.amount);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _brandHeader(businessName, 'Daily Business Report', logo),
          pw.SizedBox(height: 8),
          pw.Text(
            '${_t('Reporting date')}: ${Formatters.date(date)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 20),
          _statRow('New debts', debtTotal),
          _statRow('Payments received', paidTotal),
          _statRow('Outstanding for selected day', debtTotal - paidTotal),
          pw.Divider(),
          pw.Text(
            _t('Debt transactions'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (debts.isEmpty)
            pw.Text(_t('No debts recorded.'))
          else
            _table([
              ['Reference', 'Time', 'Amount'],
              ...debts.map(
                (debt) => [
                  debt.reference,
                  Formatters.dateTime(debt.createdAt),
                  Formatters.amount(debt.totalAmount),
                ],
              ),
            ]),
          pw.SizedBox(height: 12),
          pw.Text(
            _t('Payment transactions'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (payments.isEmpty)
            pw.Text(_t('No payments recorded.'))
          else
            _table([
              ['Reference', 'Time', 'Amount'],
              ...payments.map(
                (payment) => [
                  payment.reference,
                  Formatters.dateTime(payment.createdAt),
                  Formatters.amount(payment.amount),
                ],
              ),
            ]),
        ],
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            DbLocalizations.translate(
              'Page {page} of {pages}',
              language: language,
              arguments: {
                'page': context.pageNumber,
                'pages': context.pagesCount,
              },
            ),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  Future<Uint8List> buildDaily({
    required String businessName,
    required DateTime date,
    required List<DebtTransaction> debts,
    required List<Payment> payments,
  }) async {
    final logo = await _loadLogo();
    final pdf = pw.Document();
    final debtTotal = debts.fold<int>(0, (sum, item) => sum + item.totalAmount);
    final paidTotal = payments.fold<int>(0, (sum, item) => sum + item.amount);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          _brandHeader(businessName, 'Daily Business Report', logo),
          pw.Text('${_t('Reporting date')}: ${Formatters.date(date)}'),
          pw.SizedBox(height: 16),
          _statRow('New debts', debtTotal),
          _statRow('Payments received', paidTotal),
          _statRow('Outstanding for selected day', debtTotal - paidTotal),
          pw.Divider(),
          pw.Text(
            _t('Debt transactions'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (debts.isEmpty)
            pw.Text(_t('No debts recorded.'))
          else
            _table([
              ['Reference', 'Time', 'Amount'],
              ...debts.map(
                (debt) => [
                  debt.reference,
                  Formatters.dateTime(debt.createdAt),
                  Formatters.amount(debt.totalAmount),
                ],
              ),
            ]),
          pw.SizedBox(height: 12),
          pw.Text(
            _t('Payment transactions'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (payments.isEmpty)
            pw.Text(_t('No payments recorded.'))
          else
            _table([
              ['Reference', 'Time', 'Amount'],
              ...payments.map(
                (payment) => [
                  payment.reference,
                  Formatters.dateTime(payment.createdAt),
                  Formatters.amount(payment.amount),
                ],
              ),
            ]),
        ],
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            DbLocalizations.translate(
              'Page {page} of {pages}',
              language: language,
              arguments: {
                'page': context.pageNumber,
                'pages': context.pagesCount,
              },
            ),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
      ),
    );
    return pdf.save();
  }

  Future<Uint8List> buildTariff({
    required String businessName,
    required TariffVersion version,
    required List<Product> products,
  }) async {
    final logo = await _loadLogo();
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          _brandHeader(businessName, 'Tariff Document', logo),
          pw.Text(
            _t('Tariff: Version {number}').replaceAll(
              '{number}',
              '${version.versionNumber}',
            ),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('${_t('Created')}: ${Formatters.date(version.createdAt)}'),
          pw.SizedBox(height: 16),
          if (products.isEmpty)
            pw.Text(_t('No products are available in this tariff.'))
          else
            _table([
              ['Product / Service', 'Unit', 'Price'],
              ...products.map(
                (product) => [
                  product.name,
                  product.unit,
                  Formatters.amount(product.pricePerUnit),
                ],
              ),
            ]),
        ],
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            DbLocalizations.translate(
              'Page {page} of {pages}',
              language: language,
              arguments: {
                'page': context.pageNumber,
                'pages': context.pagesCount,
              },
            ),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
      ),
    );
    return pdf.save();
  }

  Future<void> previewTariff({
    required String businessName,
    required TariffVersion version,
    required List<Product> products,
  }) async {
    final bytes = await buildTariff(
      businessName: businessName,
      version: version,
      products: products,
    );
    await Printing.layoutPdf(onLayout: (_) => bytes);
  }

  Future<void> previewCustomerStatement({
    required String businessName,
    required Customer customer,
    required DateTime from,
    required DateTime to,
    required List<DebtTransaction> debts,
    required List<Payment> payments,
    required int openingBalance,
  }) async {
    final logo = await _loadLogo();
    final pdf = pw.Document();
    final debtTotal = debts.fold<int>(0, (sum, item) => sum + item.totalAmount);
    final paidTotal = payments.fold<int>(0, (sum, item) => sum + item.amount);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _brandHeader(businessName, 'Customer Statement', logo),
          pw.SizedBox(height: 12),
          pw.Text(customer.name),
          pw.Text(customer.phone),
          if (customer.address != null) pw.Text(customer.address!),
          pw.SizedBox(height: 12),
          pw.Text('${Formatters.date(from)} - ${Formatters.date(to)}'),
          pw.SizedBox(height: 16),
          _statRow('Opening balance', openingBalance),
          pw.Text(
            _t('Debt history'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (debts.isEmpty)
            pw.Text(_t('No debts in this period.'))
          else
            _table([
              ['Date', 'Reference', 'Amount'],
              ...debts.map(
                (debt) => [
                  Formatters.date(debt.createdAt),
                  debt.reference,
                  Formatters.amount(debt.totalAmount),
                ],
              ),
            ]),
          pw.SizedBox(height: 10),
          pw.Text(
            _t('Payment history'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (payments.isEmpty)
            pw.Text(_t('No payments in this period.'))
          else
            _table([
              ['Date', 'Reference', 'Amount'],
              ...payments.map(
                (payment) => [
                  Formatters.date(payment.createdAt),
                  payment.reference,
                  Formatters.amount(payment.amount),
                ],
              ),
            ]),
          pw.Divider(),
          _statRow('Total debt', debtTotal),
          _statRow('Total paid', paidTotal),
          _statRow('Remaining balance', openingBalance + debtTotal - paidTotal),
        ],
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            DbLocalizations.translate(
              'Page {page} of {pages}',
              language: language,
              arguments: {
                'page': context.pageNumber,
                'pages': context.pagesCount,
              },
            ),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  Future<Uint8List> buildCustomerStatement({
    required String businessName,
    required Customer customer,
    required DateTime from,
    required DateTime to,
    required List<DebtTransaction> debts,
    required List<Payment> payments,
    required int openingBalance,
  }) async {
    final logo = await _loadLogo();
    final pdf = pw.Document();
    final debtTotal = debts.fold<int>(0, (sum, debt) => sum + debt.totalAmount);
    final paidTotal = payments.fold<int>(
      0,
      (sum, payment) => sum + payment.amount,
    );
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          _brandHeader(businessName, 'Customer Statement', logo),
          pw.Text(
            customer.name,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(customer.phone),
          if (customer.address != null) pw.Text(customer.address!),
          pw.SizedBox(height: 10),
          pw.Text(
            '${_t('Period')}: ${Formatters.date(from)} - ${Formatters.date(to)}',
          ),
          pw.SizedBox(height: 12),
          _statRow('Opening balance', openingBalance),
          pw.Text(
            _t('Debt history'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (debts.isEmpty)
            pw.Text(_t('No debts in this period.'))
          else
            _table([
              ['Date', 'Reference', 'Amount'],
              ...debts.map(
                (debt) => [
                  Formatters.date(debt.createdAt),
                  debt.reference,
                  Formatters.amount(debt.totalAmount),
                ],
              ),
            ]),
          pw.SizedBox(height: 12),
          pw.Text(
            _t('Payment history'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (payments.isEmpty)
            pw.Text(_t('No payments in this period.'))
          else
            _table([
              ['Date', 'Reference', 'Amount'],
              ...payments.map(
                (payment) => [
                  Formatters.date(payment.createdAt),
                  payment.reference,
                  Formatters.amount(payment.amount),
                ],
              ),
            ]),
          pw.Divider(),
          _statRow('Total debt', debtTotal),
          _statRow('Total paid', paidTotal),
          _statRow('Remaining balance', openingBalance + debtTotal - paidTotal),
        ],
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            DbLocalizations.translate(
              'Page {page} of {pages}',
              language: language,
              arguments: {
                'page': context.pageNumber,
                'pages': context.pagesCount,
              },
            ),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
      ),
    );
    return pdf.save();
  }

  Future<Uint8List> buildBottleReport({
    required String businessName,
    required String title,
    required String period,
    required List<List<String>> summaryRows,
    required List<BottleTransaction> transactions,
    required Map<String, String> customerNames,
    String? customerDetails,
  }) async {
    final logo = await _loadLogo();
    final pdf = pw.Document();
    final movementRows = <List<String>>[
      ['Date and time', 'Customer', 'Movement', 'Bottle details'],
    ];
    for (final transaction in transactions) {
      final details = transaction.items
          .map(
            (item) => '${_t(item.bottleClass.label)}: ${item.quantity}',
          )
          .join(', ');
      movementRows.add([
        Formatters.dateTime(transaction.transactionDate),
        customerNames[transaction.customerId] ?? _t('Customer'),
        transaction.type.label,
        transaction.notes?.isNotEmpty == true
            ? '$details; ${transaction.notes}'
            : details,
      ]);
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          _brandHeader(businessName, title, logo),
          pw.Text(
            '${_t('Reporting period')}: $period',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          if (customerDetails != null) ...[
            pw.SizedBox(height: 4),
            pw.Text(customerDetails),
          ],
          pw.SizedBox(height: 14),
          pw.Text(
            _t('Bottle summary'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          _table(summaryRows),
          pw.SizedBox(height: 16),
          pw.Text(
            _t('Bottle transaction history'),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (transactions.isEmpty)
            pw.Text(_t('No bottle transactions in this reporting period.'))
          else
            _table(movementRows),
        ],
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            DbLocalizations.translate(
              'Page {page} of {pages}',
              language: language,
              arguments: {
                'page': context.pageNumber,
                'pages': context.pagesCount,
              },
            ),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
      ),
    );
    return pdf.save();
  }

  pw.Widget _statRow(String label, int amount) => pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 6),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [pw.Text(_t(label)), pw.Text(Formatters.amount(amount))],
    ),
  );
}
