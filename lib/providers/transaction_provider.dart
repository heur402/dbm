import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/debt_transaction.dart';
import '../models/payment.dart';
import '../repositories/debt_repository.dart';
import '../repositories/payment_repository.dart';
import '../utils/formatters.dart';

class TransactionProvider extends ChangeNotifier {
  final _debtRepo = DebtRepository();
  final _paymentRepo = PaymentRepository();
  final _uuid = const Uuid();

  // Dashboard summary
  int _totalDebt = 0;
  int _totalPaid = 0;
  int get totalDebt => _totalDebt;
  int get totalPaid => _totalPaid;
  int get remainingBalance => _totalDebt - _totalPaid;

  // Per-customer cache
  final Map<String, int> _customerDebt = {};
  final Map<String, int> _customerPaid = {};

  List<DebtTransaction> _recentDebts = [];
  List<Payment> _recentPayments = [];
  List<DebtTransaction> get recentDebts => _recentDebts;
  List<Payment> get recentPayments => _recentPayments;

  bool _loading = false;
  bool get loading => _loading;
  Future<void>? _loadingRequest;

  TransactionProvider() {
    loadSummary();
  }

  Future<void> loadSummary() async {
    if (_loadingRequest != null) return _loadingRequest!;
    final request = _loadSummary();
    _loadingRequest = request;
    try {
      await request;
    } finally {
      if (identical(_loadingRequest, request)) _loadingRequest = null;
    }
  }

  Future<void> _loadSummary() async {
    _loading = true;
    notifyListeners();
    try {
      _totalDebt = await _debtRepo.getTotalDebtAll();
      _totalPaid = await _paymentRepo.getTotalPaidAll();
      _recentDebts = await _debtRepo.getRecentAll(limit: 5);
      _recentPayments = await _paymentRepo.getRecentAll(limit: 5);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<int> getCustomerDebt(String customerId) async {
    final v = await _debtRepo.getTotalDebtByCustomer(customerId);
    _customerDebt[customerId] = v;
    return v;
  }

  Future<int> getCustomerPaid(String customerId) async {
    final v = await _paymentRepo.getTotalPaidByCustomer(customerId);
    _customerPaid[customerId] = v;
    return v;
  }

  Future<int> getCustomerBalance(String customerId) async {
    final debt = await getCustomerDebt(customerId);
    final paid = await getCustomerPaid(customerId);
    return debt - paid;
  }

  Future<List<DebtTransaction>> getDebtsForCustomer(String customerId) =>
      _debtRepo.getByCustomer(customerId);

  Future<List<DebtItem>> getItemsForDebt(String debtId) =>
      _debtRepo.getItemsByDebt(debtId);

  Future<List<Payment>> getPaymentsForCustomer(String customerId) =>
      _paymentRepo.getByCustomer(customerId);

  Future<DebtTransaction> recordDebt({
    required String customerId,
    required String tariffVersionId,
    required int tariffVersionNumber,
    required List<DebtItem> items,
    String? notes,
  }) async {
    final total = items.fold<int>(0, (sum, i) => sum + i.subtotal);
    final debt = DebtTransaction(
      id: _uuid.v4(),
      reference: Formatters.reference('DBT'),
      customerId: customerId,
      tariffVersionId: tariffVersionId,
      tariffVersionNumber: tariffVersionNumber,
      totalAmount: total,
      notes: notes,
      createdAt: DateTime.now(),
    );
    final debtItems = items.map((i) => DebtItem(
      id: _uuid.v4(),
      debtTransactionId: debt.id,
      productId: i.productId,
      productName: i.productName,
      productUnit: i.productUnit,
      pricePerUnit: i.pricePerUnit,
      quantity: i.quantity,
      subtotal: i.subtotal,
    )).toList();
    await _debtRepo.insertDebt(debt, debtItems);
    await loadSummary();
    return debt;
  }

  Future<Payment> recordPayment({
    required String customerId,
    required int amount,
    required PaymentMethod method,
    String? externalReference,
    String? notes,
  }) async {
    final payment = Payment(
      id: _uuid.v4(),
      reference: Formatters.reference('PMT'),
      customerId: customerId,
      amount: amount,
      method: method,
      externalReference: externalReference,
      notes: notes,
      createdAt: DateTime.now(),
    );
    await _paymentRepo.insert(payment);
    await loadSummary();
    return payment;
  }

  Future<List<DebtTransaction>> getDebtsByDateRange(DateTime from, DateTime to) =>
      _debtRepo.getByDateRange(from, to);

  Future<List<Payment>> getPaymentsByDateRange(DateTime from, DateTime to) =>
      _paymentRepo.getByDateRange(from, to);

  Future<List<DebtTransaction>> getDebtsByCustomerAndRange(String cId, DateTime from, DateTime to) =>
      _debtRepo.getByCustomerAndDateRange(cId, from, to);

  Future<List<Payment>> getPaymentsByCustomerAndRange(String cId, DateTime from, DateTime to) =>
      _paymentRepo.getByCustomerAndDateRange(cId, from, to);

  Future<List<DebtTransaction>> getArchivedDebts() => _debtRepo.getArchived();
  Future<List<Payment>> getArchivedPayments() => _paymentRepo.getArchived();

  Future<void> restoreDebt(String id) async {
    await _debtRepo.setArchived(id, false);
    await loadSummary();
  }

  Future<void> restorePayment(String id) async {
    await _paymentRepo.setArchived(id, false);
    await loadSummary();
  }

  Future<void> permanentlyDeleteDebt(String id) async {
    await _debtRepo.permanentlyDelete(id);
    await loadSummary();
  }

  Future<void> permanentlyDeletePayment(String id) async {
    await _paymentRepo.permanentlyDelete(id);
    await loadSummary();
  }
}
