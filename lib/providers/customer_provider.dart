import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/customer.dart';
import '../repositories/customer_repository.dart';

class CustomerProvider extends ChangeNotifier {
  final _repo = CustomerRepository();
  final _uuid = const Uuid();

  List<Customer> _customers = [];
  List<Customer> get customers => _customers;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  Future<void> loadAll() async {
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

  Future<List<Customer>> search(String query) => _repo.search(query);

  List<Customer> get activeCustomers => _customers.where((c) => !c.isArchived).toList();
}
