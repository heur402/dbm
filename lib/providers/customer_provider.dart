import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/customer.dart';
import '../repositories/customer_repository.dart';

class CustomerProvider extends ChangeNotifier {
  final _repo = CustomerRepository();
  final _uuid = const Uuid();

  List<Customer> _customers = [];
  List<Customer> get customers => _customers;
  Future<void>? _loadingRequest;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  CustomerProvider() {
    loadAll();
  }

  Future<void> loadAll() async {
    if (_loadingRequest != null) return _loadingRequest!;
    final request = _loadAll();
    _loadingRequest = request;
    try {
      await request;
    } finally {
      if (identical(_loadingRequest, request)) _loadingRequest = null;
    }
  }

  Future<void> _loadAll() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _customers = await _repo.getAll();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Customer?> getById(String id) => _repo.getById(id);

  Future<Customer> addCustomer({
    required String name,
    required String phone,
    String? address,
    String? notes,
  }) async {
    final now = DateTime.now();
    final customer = Customer(
      id: _uuid.v4(),
      name: name.trim(),
      phone: phone.trim(),
      address: address?.trim(),
      notes: notes?.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await _repo.insert(customer);
    await loadAll();
    return customer;
  }

  Future<void> updateCustomer(Customer customer) async {
    await _repo.update(customer.copyWith(updatedAt: DateTime.now()));
    await loadAll();
  }

  Future<void> archiveCustomer(String id) async {
    await _repo.archive(id);
    await loadAll();
  }

  Future<void> restoreCustomer(String id) async {
    await _repo.restore(id);
    await loadAll();
  }

  Future<void> permanentlyDeleteCustomer(String id) async {
    await _repo.permanentlyDelete(id);
    await loadAll();
  }

  Future<List<Customer>> getArchived() => _repo.getAll(includeArchived: true).then(
        (items) => items.where((customer) => customer.isArchived).toList(),
      );

  Future<List<Customer>> search(String query) => _repo.search(query);

  List<Customer> get activeCustomers => _customers.where((c) => !c.isArchived).toList();
}
