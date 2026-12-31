import "../models/models.dart";

abstract class WarrantyStore {
  Future<void> init();
  Future<List<Product>> products();
  Future<List<DocumentFile>> documents();
  Future<List<Claim>> claims();
  Future<void> upsertProduct(Product product);
  Future<void> upsertDocument(DocumentFile document);
  Future<void> upsertClaim(Claim claim);
  Future<void> deleteProduct(String id);
}

class MemoryWarrantyStore implements WarrantyStore {
  final _products = <String, Product>{};
  final _documents = <String, DocumentFile>{};
  final _claims = <String, Claim>{};

  @override
  Future<void> init() async {}

  @override
  Future<List<Product>> products() async => _products.values.toList();

  @override
  Future<List<DocumentFile>> documents() async => _documents.values.toList();

  @override
  Future<List<Claim>> claims() async => _claims.values.toList();

  @override
  Future<void> upsertProduct(Product product) async {
    _products[product.id] = product;
  }

  @override
  Future<void> upsertDocument(DocumentFile document) async {
    _documents[document.id] = document;
  }

  @override
  Future<void> upsertClaim(Claim claim) async {
    _claims[claim.id] = claim;
  }

  @override
  Future<void> deleteProduct(String id) async {
    _products.remove(id);
    _documents.removeWhere((_, doc) => doc.productId == id);
    _claims.removeWhere((_, claim) => claim.productId == id);
  }
}
