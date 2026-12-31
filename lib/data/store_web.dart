import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "../models/models.dart";
import "warranty_store.dart";

Future<WarrantyStore> openWarrantyStore() async {
  final store = PrefsWarrantyStore();
  await store.init();
  return store;
}

/// Web fallback that mirrors the SQLite schema in local storage.
/// Native iOS/Android builds persist with SQLite via [store_io.dart].
class PrefsWarrantyStore implements WarrantyStore {
  static const _productsKey = "wb_products";
  static const _documentsKey = "wb_documents";
  static const _claimsKey = "wb_claims";

  late SharedPreferences _prefs;
  final _products = <String, Product>{};
  final _documents = <String, DocumentFile>{};
  final _claims = <String, Claim>{};

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _read(_productsKey, Product.fromMap, _products, (item) => item.id);
    _read(_documentsKey, DocumentFile.fromMap, _documents, (item) => item.id);
    _read(_claimsKey, Claim.fromMap, _claims, (item) => item.id);
  }

  void _read<T>(
    String key,
    T Function(Map<String, Object?>) parse,
    Map<String, T> target,
    String Function(T) idOf,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    final list = (jsonDecode(raw) as List).cast<Map>();
    for (final item in list) {
      final parsed = parse(Map<String, Object?>.from(item));
      target[idOf(parsed)] = parsed;
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _productsKey,
      jsonEncode(_products.values.map((e) => e.toMap()).toList()),
    );
    await _prefs.setString(
      _documentsKey,
      jsonEncode(_documents.values.map((e) => e.toMap()).toList()),
    );
    await _prefs.setString(
      _claimsKey,
      jsonEncode(_claims.values.map((e) => e.toMap()).toList()),
    );
  }

  @override
  Future<List<Product>> products() async => _products.values.toList();

  @override
  Future<List<DocumentFile>> documents() async => _documents.values.toList();

  @override
  Future<List<Claim>> claims() async => _claims.values.toList();

  @override
  Future<void> upsertProduct(Product product) async {
    _products[product.id] = product;
    await _persist();
  }

  @override
  Future<void> upsertDocument(DocumentFile document) async {
    _documents[document.id] = document;
    await _persist();
  }

  @override
  Future<void> upsertClaim(Claim claim) async {
    _claims[claim.id] = claim;
    await _persist();
  }

  @override
  Future<void> deleteProduct(String id) async {
    _products.remove(id);
    _documents.removeWhere((_, doc) => doc.productId == id);
    _claims.removeWhere((_, claim) => claim.productId == id);
    await _persist();
  }
}
