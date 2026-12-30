import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/tariff.dart';
import '../repositories/tariff_repository.dart';

class TariffProvider extends ChangeNotifier {
  final _repo = TariffRepository();
  final _uuid = const Uuid();

  List<TariffVersion> _versions = [];
  List<TariffVersion> get versions => _versions;

  TariffVersion? _activeVersion;
  TariffVersion? get activeVersion => _activeVersion;

  Map<String, List<Product>> _productsByVersion = {};

  bool _loading = false;
  bool get loading => _loading;
  Future<void>? _loadingRequest;

  TariffProvider() {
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
    notifyListeners();
    try {
      _versions = await _repo.getAllVersions();
      _activeVersion = _versions.where((v) => v.isActive).firstOrNull;
      _productsByVersion = {};
      for (final v in _versions) {
        _productsByVersion[v.id] = await _repo.getProductsByVersion(v.id);
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  List<Product> getProducts(String versionId) =>
      _productsByVersion[versionId] ?? [];

  Future<TariffVersion> createNewVersion({String? notes}) async {
    final nextNum = await _repo.getNextVersionNumber();
    final previousVersion = await _repo.getActiveVersion();
    final previousProducts = previousVersion == null
        ? <Product>[]
        : await _repo.getProductsByVersion(previousVersion.id);
    final version = TariffVersion(
      id: _uuid.v4(),
      versionNumber: nextNum,
      notes: notes,
      isActive: true,
      createdAt: DateTime.now(),
    );
    final copiedProducts = previousProducts
        .map(
          (product) => Product(
            id: _uuid.v4(),
            tariffVersionId: version.id,
            name: product.name,
            unit: product.unit,
            pricePerUnit: product.pricePerUnit,
          ),
        )
        .toList();
    await _repo.insertVersionWithProducts(version, copiedProducts);
    await loadAll();
    return version;
  }

  Future<void> addProduct({
    required String versionId,
    required String name,
    required String unit,
    required int pricePerUnit,
  }) async {
    final product = Product(
      id: _uuid.v4(),
      tariffVersionId: versionId,
      name: name.trim(),
      unit: unit.trim(),
      pricePerUnit: pricePerUnit,
    );
    await _repo.insertProduct(product);
    _productsByVersion[versionId] = await _repo.getProductsByVersion(versionId);
    notifyListeners();
  }

  Future<void> updateProduct(Product product) async {
    await _repo.updateProduct(product);
    _productsByVersion[product.tariffVersionId] = await _repo
        .getProductsByVersion(product.tariffVersionId);
    notifyListeners();
  }

  Future<void> deleteProduct(String id, String versionId) async {
    await _repo.deleteProduct(id);
    _productsByVersion[versionId] = await _repo.getProductsByVersion(versionId);
    notifyListeners();
  }
}
