import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/customer.dart';
import '../models/debt_transaction.dart';
import '../models/payment.dart';
import '../utils/formatters.dart';

class ReportService {
  Future<void> previewDaily({
    required String businessName,
    required DateTime date,
    required List<DebtTransaction> debts,
    required List<Payment> payments,
  }) async {
    final pdf = pw.Document();
    final debtTotal = debts.fold<int>(0, (sum, item) => sum + item.totalAmount);
    final paidTotal = payments.fold<int>(0, (sum, item) => sum + item.amount);

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Header(
          level: 0,
          child: pw.Text(businessName,
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        ),
        pw.Text('Daily Business Report',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.Text(Formatters.date(date)),
        pw.SizedBox(height: 20),
        _statRow('New debts', debtTotal),
        _statRow('Payments received', paidTotal),
        pw.Divider(),
        pw.Text('Transaction references'),
        pw.SizedBox(height: 8),
        ...debts.map((debt) => pw.Text('${debt.reference}  ${Formatters.amount(debt.totalAmount)}')),
        ...payments.map((payment) => pw.Text('${payment.reference}  ${Formatters.amount(payment.amount)}')),
      ],
    ));
    await Printing.layoutPdf(onLayout: (_) => pdf.save());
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
    final pdf = pw.Document();
    final debtTotal = debts.fold<int>(0, (sum, item) => sum + item.totalAmount);
    final paidTotal = payments.fold<int>(0, (sum, item) => sum + item.amount);

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Header(
          level: 0,
          child: pw.Text(businessName,
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        ),
        pw.Text('Customer Statement',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 12),
        pw.Text(customer.name),
        pw.Text(customer.phone),
        if (customer.address != null) pw.Text(customer.address!),
        pw.SizedBox(height: 12),
        pw.Text('${Formatters.date(from)} - ${Formatters.date(to)}'),
        pw.SizedBox(height: 16),
        _statRow('Opening balance', openingBalance),
        pw.Text('Debt history',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        ...debts.map((debt) => pw.Text(
            '${Formatters.date(debt.createdAt)}  ${debt.reference}  ${Formatters.amount(debt.totalAmount)}')),
        pw.SizedBox(height: 10),
        pw.Text('Payment history',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        ...payments.map((payment) => pw.Text(
            '${Formatters.date(payment.createdAt)}  ${payment.reference}  ${Formatters.amount(payment.amount)}')),
        pw.Divider(),
        _statRow('Total debt', debtTotal),
        _statRow('Total paid', paidTotal),
        _statRow('Remaining balance', openingBalance + debtTotal - paidTotal),
      ],
    ));
    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  pw.Widget _statRow(String label, int amount) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [pw.Text(label), pw.Text(Formatters.amount(amount))],
        ),
      );
}
